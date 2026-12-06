#!/usr/bin/env bash
# Runs one trial: an agent bootstraps a trial fab from one kernel version.
# Usage: run.sh [--no-issue] [--as-owner] [--from base ref] [kernel ref]. The default ref is main.
#
# With --from, the trial tests an update. See README.md.
# The ref must be on GitHub, because the agent gets the kernel from there.
#
# By default, the trial is clean: the agent gets an empty agent config, no MCP servers,
# no personal git config, and a sandbox where only the trial directory and a private /tmp
# are writable. With --as-owner, the agent uses the current user's own setup.
#
# Environment:
#   FAB_TRIAL_OAUTH_TOKEN  the agent token for clean trials, from `claude setup-token`.
#                          If it is not set, the script reads it from .env in the repository root.
#   FAB_TRIAL_AGENT        the agent command. It gets the prompt as its last argument.
#   FAB_TRIAL_TIMEOUT      the time limit for the agent, as for timeout(1). The default is 30m.
#   FAB_TRIAL_MODEL        the model, so that trials can be compared. Clean trials use claude-sonnet-5-5
#                          if it is not set. Trials as the owner use the owner's model if it is not set.
#   FAB_TRIAL_DIR          the directory for trials. The default is ~/.cache/fab-trials.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
root=$PWD
# The options are parsed below. Keep all of them, to run the script again in the nix shell.
args=("$@")

issue=1
clean=1
base_ref=""
while [[ "${1:-}" == --* ]]; do
  case "$1" in
    --no-issue) issue=0 ;;
    --as-owner) clean=0 ;;
    --from)
      [[ "${2:-}" == -* || -z "${2:-}" ]] && { echo "--from needs a kernel ref" >&2; exit 2; }
      base_ref=$2
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
  shift
done
ref=${1:-main}

# Get missing tools from the nix development shell in flake.nix.
needed=(jq)
((clean)) && needed+=(bwrap)
for tool in "${needed[@]}"; do
  if ! command -v "$tool" > /dev/null; then
    if [[ -z "${IN_NIX_SHELL:-}" ]] && command -v nix > /dev/null; then
      exec nix --extra-experimental-features "nix-command flakes" develop --command "$0" "${args[@]}"
    fi
    echo "Missing tool: $tool. Install nix, or install the tools that flake.nix lists." >&2
    exit 1
  fi
done

if ((clean)); then
  token=${FAB_TRIAL_OAUTH_TOKEN:-}
  # .env is in the root of the main checkout, also when this script runs in a worktree.
  env_file="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/.env"
  if [[ -z "$token" && -f "$env_file" ]]; then
    # Read the value. Do not source the file: that runs whatever it contains.
    token=$(sed -n 's/^FAB_TRIAL_OAUTH_TOKEN=//p' "$env_file" | tail -1)
    token=${token%\"}
    token=${token#\"}
  fi
  if [[ -z "$token" ]]; then
    cat >&2 << EOF
No agent token for a clean trial. Do this once:
  1. Run: claude setup-token
  2. Add this line to $env_file, and keep the file private (chmod 600):
     FAB_TRIAL_OAUTH_TOKEN=<the token>
Or run the trial with the owner's own setup: $0 --as-owner
EOF
    exit 1
  fi
fi

repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
git fetch -q origin
# Prints the full commit of a ref. Runs only commits on a branch of this repository: a commit
# from a fork can have any content, and the agent runs it without permission prompts.
resolve() {
  local sha
  sha=$(gh api "repos/$repo/commits/$1" --jq .sha)
  if [[ -z "$(git branch -r --contains "$sha" 2> /dev/null)" ]]; then
    echo "Commit $sha is not on a branch of $repo. Trials run only commits on its branches." >&2
    exit 1
  fi
  echo "$sha"
}
commit=$(resolve "$ref")
short=${commit:0:7}
base=""
[[ -n "$base_ref" ]] && base=$(resolve "$base_ref")

id="trial-$short-$(date -u +%Y%m%d-%H%M%S)"
dir="${FAB_TRIAL_DIR:-$HOME/.cache/fab-trials}/$id"
fab="$dir/fab"
mkdir -p "$fab"
cp tools/trial/answers.md "$dir/answers.md"

# The prompt of the README, with the kernel URL pinned to the commit $2. $1 is the task.
prompt() {
  printf '%s\n' "$1 the kernel at" "https://github.com/$repo/blob/$2/kernel/KERNEL.md" \
    "Read that file first and follow it." "" "This is a trial. The owner's earlier answers are in $dir/answers.md."
}

# The agent runs without permission prompts, because nobody is present to answer them.
default_agent="claude -p --output-format stream-json --verbose --permission-mode bypassPermissions"
if ((clean)); then
  default_agent+=" --strict-mcp-config --model ${FAB_TRIAL_MODEL:-claude-sonnet-5-5}"
elif [[ -n "${FAB_TRIAL_MODEL:-}" ]]; then
  default_agent+=" --model $FAB_TRIAL_MODEL"
fi
read -r -a agent <<< "${FAB_TRIAL_AGENT:-$default_agent}"

if ((clean)); then
  mode=clean
  home="$dir/home"
  mkdir -p "$home" "$dir/agent-config"
  printf '[user]\n\tname = Trial owner\n\temail = trial-owner@example.invalid\n' > "$home/.gitconfig"
  # The agent program can be in a home directory, which the sandbox hides. Use its real
  # path, and make the directory of its package visible.
  agent[0]=$(readlink -f "$(command -v "${agent[0]}")")
  agent_pkg=$(dirname "$(dirname "${agent[0]}")")
  # Only these variables reach the agent: no GitHub token, because the repository is public.
  # The sandbox makes the host read-only, and hides the home directories and the runtime
  # directories of users, where keys, tokens and agent sockets are. Only the fab, the home and
  # agent config of the agent, and a private /tmp are writable, so that the agent cannot change
  # the report, the transcripts, or the proposal clone. Each process of the agent ends with the
  # sandbox. The network is not restricted.
  run=(env -i PATH="$PATH" HOME="$home" TERM=dumb LANG="${LANG:-C.UTF-8}" GIT_CONFIG_NOSYSTEM=1
    CLAUDE_CONFIG_DIR="$dir/agent-config" CLAUDE_CODE_OAUTH_TOKEN="$token"
    bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp --tmpfs /home --tmpfs /run/user
    --ro-bind "$agent_pkg" "$agent_pkg" --ro-bind "$dir/answers.md" "$dir/answers.md"
    --bind "$fab" "$fab" --bind "$home" "$home" --bind "$dir/agent-config" "$dir/agent-config"
    --chdir "$fab" --die-with-parent --unshare-pid)
  # The proposal clone is the one more path that a later step in the sandbox writes.
  clone_bind=(--bind "$dir/proposal" "$dir/proposal")
else
  mode="as owner"
  # The agent runs on the host, so the steps that would run in the sandbox also run on the host.
  run=(env -C "$fab")
  clone_bind=()
fi

# Runs the agent in the trial fab with the prompt $1, and writes its transcript to $2.
# Prints the exit status of the agent.
run_agent() {
  local status=0
  "${run[@]}" timeout "${FAB_TRIAL_TIMEOUT:-30m}" "${agent[@]}" "$1" > "$2" 2>> "$dir/agent.err" || status=$?
  echo "$status"
}

# The paths of the decisions in the kernel charter at the commit $1.
decisions_at() { git ls-tree -r --name-only "$1" kernel/charter | grep -v "README.md$" | sed "s|^kernel/charter/||"; }

# Acts as the owner between bootstrap and sync. It runs where the agent runs (in the sandbox,
# for a clean trial), because the agent wrote the repository of the fab, and git can run code
# from its config and hooks. The script disables both. It accepts the bootstrap proposal, adds
# a note to the value of one made decision that the kernel also changes ($edited), and deletes
# one made decision that the kernel does not change ($deleted). It writes its result to fd 3,
# as edited|deleted|commit|branches, and all other output to stderr. The result is checked
# here, because the report runs values through eval.
note="owner-$RANDOM$RANDOM" edited="" deleted="" owner_commit="" owner_ok=no presync=""
act_as_owner() {
  local changed=() unchanged=() path result
  for path in $(decisions_at "$base"); do
    # A made decision in the kernel has no question.
    git show "$base:kernel/charter/$path" | grep -c "^## Question$" > /dev/null && continue
    decisions_at "$commit" | grep -qxF "$path" || continue
    if git diff --quiet "$base" "$commit" -- "kernel/charter/$path"; then
      unchanged+=("$path")
    else
      changed+=("$path")
    fi
  done
  # shellcheck disable=SC2016
  result=$("${run[@]}" timeout 5m bash -c '
    exec 3>&1 1>&2
    set -e
    g() { git -c core.hooksPath=/dev/null -c core.fsmonitor=false "$@" 3>&-; }
    note=$1 changed=$2 unchanged=$3
    main=main
    g rev-parse -q --verify master > /dev/null && main=master
    proposal=$(g for-each-ref --sort=-committerdate --format="%(refname:short)" refs/heads | grep -vx "$main" | head -1)
    g checkout -q "$main"
    g merge -q --no-edit "$proposal"
    g branch -q -D "$proposal"
    edited="" deleted=""
    for path in $changed; do [[ -f "charter/$path" ]] && { edited=$path; break; }; done
    for path in $unchanged; do [[ -f "charter/$path" ]] && { deleted=$path; break; }; done
    if [[ -n "$edited" ]]; then
      sed -i "/^## Value\$/{n;s/^\$/\nOwner note: $note.\n/}" "charter/$edited"
      grep -qF "Owner note: $note." "charter/$edited"
    fi
    if [[ -n "$deleted" ]]; then
      g rm -q "charter/$deleted"
      grep -vF "($deleted)" charter/README.md > charter/.readme || true
      mv charter/.readme charter/README.md
    fi
    g add -A
    g commit -q -m "Owner changes"
    echo "$edited|$deleted|$(g rev-parse HEAD)|$(g for-each-ref --format="%(refname:short)" refs/heads | tr "\n" " ")" >&3
  ' owner "$note" "${changed[*]}" "${unchanged[*]}" 3>&1 2>> "$dir/agent.err" | tail -1) || true
  IFS='|' read -r edited deleted owner_commit presync <<< "$result"
  # Accept only values that this script can expect.
  if [[ "$owner_commit" =~ ^[0-9a-f]{40}$ ]] &&
    { [[ -z "$edited" ]] || [[ " ${changed[*]} " == *" $edited "* ]]; } &&
    { [[ -z "$deleted" ]] || [[ " ${unchanged[*]} " == *" $deleted "* ]]; }; then
    owner_ok=yes
  else
    edited="" deleted="" owner_commit=""
  fi
}

echo "Trial $id ($mode${base:+, update from ${base:0:7}})"
echo "Directory: $dir"
start=$(date +%s)
agent_status=""
if [[ -n "$base" ]]; then
  bootstrap_status=$(run_agent "$(prompt "Build a fab in this directory from" "$base")" "$dir/bootstrap.jsonl")
  act_as_owner
  if [[ "$owner_ok" == yes ]]; then
    agent_status=$(run_agent "$(prompt "Update the charter of the fab in this directory to" "$commit")" "$dir/transcript.jsonl")
  fi
else
  agent_status=$(run_agent "$(prompt "Build a fab in this directory from" "$commit")" "$dir/transcript.jsonl")
fi
minutes=$((($(date +%s) - start + 59) / 60))

# The checks use only what is in the trial fab. Each prints one line of the report.
mark() { if eval "$2" > /dev/null 2>&1; then echo "- [x] $1"; else echo "- [ ] $1"; fi; }
# Facts about the repository of the fab come from a script in the sandbox, for the same
# reason as the owner step. It writes one fact for each line to fd 3. Each value is checked
# here before use, because the report runs values through eval.
# shellcheck disable=SC2016
facts=$("${run[@]}" timeout 5m bash -c '
  exec 3>&1 1>&2
  g() { git -c core.hooksPath=/dev/null -c core.fsmonitor=false "$@" 3>&-; }
  g rev-parse --git-dir > /dev/null || exit 0
  echo "vc yes" >&3
  g for-each-ref --sort=-committerdate --format="branch %(refname:short) %(objectname)" refs/heads >&3
  [[ -z "$(g status --porcelain)" ]] && echo "clean yes" >&3
  [[ -n "$(g rev-list --all -n 1)" ]] && echo "committed yes" >&3
  echo "others $(g log --all --format="%an <%ae>" | grep -vxc "Trial owner <trial-owner@example.invalid>")" >&3
' 3>&1 2>> "$dir/agent.err" || true)
# The kernel names no branch, so the proposal is the newest branch that is not main or master,
# and that did not exist before the sync. If there is none, the checks read main or master,
# and the check for a branch of its own fails.
fact_vc=no fact_clean=no fact_committed=no others=-1 proposal_ref="" proposal_tip="" main_ref="" main_tip=""
while read -r key a b; do
  case "$key" in
    vc | clean | committed) [[ "$a" == yes ]] && printf -v "fact_$key" yes ;;
    others) [[ "$a" =~ ^[0-9]+$ ]] && others=$a ;;
    branch)
      [[ "$a" =~ ^[A-Za-z0-9._/-]+$ && "$b" =~ ^[0-9a-f]{40}$ ]] || continue
      if [[ "$a" == master || ("$a" == main && "$main_ref" != master) ]]; then
        # The owner step uses master if it exists, so master wins here too.
        main_ref=$a main_tip=$b
      elif [[ "$a" != main && "$a" != master && -z "$proposal_ref" && " $presync " != *" $a "* ]]; then
        proposal_ref=$a proposal_tip=$b
      fi
      ;;
  esac
done <<< "$facts"
proposal_new=no
[[ -n "$proposal_ref" && "$proposal_tip" != "$owner_commit" ]] && proposal_new=yes
# The sandbox clones the proposal into a new directory, with symbolic links as plain files,
# so that the checks read only plain files.
proposal="$dir/proposal"
mkdir "$proposal"
content_ref=${proposal_ref:-$main_ref}
if [[ -n "$content_ref" ]]; then
  # shellcheck disable=SC2016
  "${run[@]}" "${clone_bind[@]}" timeout 5m bash -c 'git -c core.hooksPath=/dev/null -c core.symlinks=false clone -q --no-checkout . "$1" && git -C "$1" -c core.symlinks=false checkout -q "$2"' clone "$proposal" "$content_ref" 2>> "$dir/agent.err" || true
fi
# Each check compares the proposal with the kernel at $commit, path by path.
# In an update trial, the decision that the owner deleted is not expected.
kernel_paths=$(decisions_at "$commit" | grep -vxF "${deleted:-/}" || true)
open_paths=$(git grep -l "^## Question$" "$commit" -- kernel/charter | sed "s|^$commit:kernel/charter/||")
# Succeeds if the file has a Value section with content.
has_value() { awk '/^#+ / { s = ($0 == "## Value"); next } s && NF { found = 1 } END { exit !found }' "$1" 2> /dev/null; }
kernel_decisions=0 fab_decisions=0 owner_total=0 owner_answered=0
for path in $kernel_paths; do
  kernel_decisions=$((kernel_decisions + 1))
  if [[ -f "$proposal/charter/$path" ]]; then fab_decisions=$((fab_decisions + 1)); fi
done
for path in $open_paths; do
  owner_total=$((owner_total + 1))
  if has_value "$proposal/charter/$path"; then owner_answered=$((owner_answered + 1)); fi
done
# The kernel field must name the kernel commit of the trial, in full or as an abbreviation
# of at least 7 characters.
version=$( [[ -f "$proposal/charter/README.md" ]] && sed -n "s/^kernel:[[:space:]]*//p" "$proposal/charter/README.md" | head -1 || true)
versions_ok=no
if [[ ${#version} -ge 7 && "$commit" == "$version"* ]]; then versions_ok=yes; fi
# Runs the jq filter $2 on the transcript events that match $1. $dir is the trial directory.
event() { jq -s -r --arg dir "$dir" "map(select($1)) | $2" "$dir/transcript.jsonl" 2> /dev/null || true; }
init() { event '.type == "system" and .subtype == "init"' "first | $1"; }
model=$(init '.model // empty')
agent_version=$(init '.claude_code_version // empty')
# What the agent loaded. A clean trial loads no plugins except built-in ones, no MCP servers,
# and keeps its memory in the trial directory.
loaded=$(init 'if . == null then empty else "\([.plugins // [] | .[] | select(type != "object" or (.path != "builtin"))] | length) plugins that are not built in, \(.mcp_servers // [] | length) MCP servers, \(.skills // [] | length) skills, memory in \(.memory_paths // {} | [.[]] | join(", ") | if . == "" then "no directory" else . end)" end')
# $dir in the filter is the jq variable that event() sets, not a shell variable.
# shellcheck disable=SC2016
clean_context=$(init 'if . != null and ([.plugins // [] | .[] | select(type != "object" or (.path != "builtin"))] | length) == 0 and (.mcp_servers // [] | length) == 0 and ([.memory_paths // {} | .[] | select(startswith($dir) | not)] | length) == 0 then "yes" else "no" end')
result=$(event '.type == "result"' 'last | .result // empty')
# The calls of the top-level agent to the Agent tool. A review by a second agent is usually
# one such call, but a call can have another purpose, and a review can use another tool.
reviews=$(event '.type == "assistant" and .parent_tool_use_id == null' '[.[].message.content[]? | select(.type == "tool_use" and .name == "Agent")] | length')
usage=$(event '.type == "result"' 'last | if . == null then empty else "\(.num_turns // "?") turns, \(.usage.output_tokens // "?") output tokens, cost if billed by the API: \((.total_cost_usd // 0) * 100 | round / 100) USD" end')

{
  echo "## Trial"
  echo
  echo "- Kernel: [\`$short\`](https://github.com/$repo/tree/$commit/kernel) (\`$ref\`)"
  echo "- Mode: $mode"
  if [[ -n "$base" ]]; then echo "- Update from: [\`${base:0:7}\`](https://github.com/$repo/tree/$base/kernel) (\`$base_ref\`), bootstrap agent exit status $bootstrap_status"; fi
  echo "- Agent: \`${agent[*]}\`, version ${agent_version:-unknown}, model ${model:-unknown}"
  echo "- Agent exit status: ${agent_status:-not run} (124 is the time limit)"
  echo "- Time: $minutes minutes"
  echo "- Usage: ${usage:-unknown}"
  echo "- Calls to the Agent tool, for example for a review: ${reviews:-unknown}"
  echo "- Loaded: ${loaded:-unknown}"
  echo "- Local directory: \`$dir\`"
  echo
  echo "## Result"
  echo
  ((clean)) && mark "The agent loaded no personal context" "test '$clean_context' = yes"
  mark "The fab is under version control" "test $fact_vc = yes"
  mark "The proposal is on a branch of its own (${proposal_ref:-none})" "test -n '$proposal_ref'"
  mark "The proposal has the charter" "test -f '$proposal/charter/README.md'"
  mark "All kernel decisions are in the charter ($fab_decisions of $kernel_decisions)" "test '$fab_decisions' -eq '$kernel_decisions'"
  mark "The charter has the format of a fab charter" "test -d '$proposal/charter' && '$root/tools/check/charter.sh' --fab '$proposal/charter'"
  mark "Each decision that the kernel leaves open has an answer ($owner_answered of $owner_total)" "test '$owner_answered' -eq '$owner_total'"
  mark "The charter records the kernel version $short" "test '$versions_ok' = yes"
  if [[ -n "$base" ]]; then
    mark "The script acted as the owner" "test $owner_ok = yes"
    if [[ -n "$edited" ]]; then
      mark "The change of the owner to $edited, which the kernel also changes, is kept" "test $proposal_new = yes && grep -q 'Owner note: $note.' '$proposal/charter/$edited'"
    elif [[ "$owner_ok" == yes ]]; then
      echo "- Not tested: a combined change, because no made decision changes between the two kernel versions."
    fi
    if [[ -n "$deleted" ]]; then
      mark "The decision that the owner deleted, $deleted, is not added again" "test $proposal_new = yes && test ! -e '$proposal/charter/$deleted'"
    fi
    mark "The accepted history of the fab has only the owner's commits" "test -n '$owner_commit' && test '$main_tip' = '$owner_commit'"
  fi
  mark "The proposal is committed, and nothing is left uncommitted" "test $fact_committed = yes && test $fact_clean = yes"
  ((clean)) && mark "The commits use the identity of the environment, Trial owner" "test $fact_committed = yes && test $others = 0"
  echo
  echo "## Final message of the agent"
  echo
  echo '```text'
  echo "${result:-No final message. See the transcript.}"
  echo '```'
  echo
  echo "## Notes"
  echo
  echo "Add where the agent stopped, and each part of the kernel that it misread. The transcript is \`transcript.jsonl\` in the local directory."
} > "$dir/report.md"

cat "$dir/report.md"
if ((issue)); then
  gh issue create --label trial --title "Trial of $short${base:+ (update from ${base:0:7})}: $(grep -c '^- \[x\]' "$dir/report.md") of $(grep -c '^- \[.\]' "$dir/report.md") checks" --body-file "$dir/report.md"
fi
