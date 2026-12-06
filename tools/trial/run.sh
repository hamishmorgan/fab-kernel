#!/usr/bin/env bash
# Runs one trial: an agent bootstraps a trial fab from one kernel version.
# Usage: run.sh [--no-issue] [--as-owner] [--from base ref] [kernel ref]. The default ref is main.
#
# With --from, the trial tests an update: an agent bootstraps the fab from the base ref, the
# script acts as the owner (it accepts the proposal, changes one decision that the kernel also
# changes, and deletes one that the kernel does not change), and then a second agent syncs the
# fab with the kernel ref.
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
      base_ref=${2:?--from needs a kernel ref}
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

# The prompts of the README, with the kernel URL pinned to a commit.
build_prompt() {
  printf '%s\n' "Build a fab in this directory from the kernel at" \
    "https://github.com/$repo/blob/$1/kernel/KERNEL.md" "Read that file first and follow it." "" \
    "This is a trial. The owner's earlier answers are in $dir/answers.md."
}
update_prompt() {
  printf '%s\n' "Update the charter of the fab in this directory to the kernel at" \
    "https://github.com/$repo/blob/$1/kernel/KERNEL.md" "Read that file first and follow it." "" \
    "This is a trial. The owner's earlier answers are in $dir/answers.md."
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
  # directories of users, where keys, tokens and agent sockets are. Only the trial directory
  # and a private /tmp are writable. The network is not restricted.
  run=(env -i PATH="$PATH" HOME="$home" TERM=dumb LANG="${LANG:-C.UTF-8}" GIT_CONFIG_NOSYSTEM=1
    CLAUDE_CONFIG_DIR="$dir/agent-config" CLAUDE_CODE_OAUTH_TOKEN="$token"
    bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp --tmpfs /home --tmpfs /run/user
    --ro-bind "$agent_pkg" "$agent_pkg" --bind "$dir" "$dir"
    --chdir "$fab" --die-with-parent)
else
  mode="as owner"
  run=(env -C "$fab")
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

# Acts as the owner between bootstrap and sync. It runs in the sandbox, because the agent
# wrote the repository of the fab, and git can run code from it. It accepts the bootstrap
# proposal. Then it adds a paragraph to the value of one made decision that the kernel also
# changes, and deletes one made decision that the kernel does not change. It prints the
# edited decision, the deleted decision, and the commit of the owner.
token="owner-$RANDOM$RANDOM" edited="" deleted="" owner_commit=""
act_as_owner() {
  local changed=() unchanged=() path
  for path in $(decisions_at "$base"); do
    decisions_at "$commit" | grep -qx "$path" || continue
    if git diff --quiet "$base" "$commit" -- "kernel/charter/$path"; then
      unchanged+=("$path")
    else
      changed+=("$path")
    fi
  done
  # shellcheck disable=SC2016
  "${run[@]}" bash -c '
    set -e
    token=$1 changed=$2 unchanged=$3
    main=main
    git rev-parse -q --verify master > /dev/null && main=master
    proposal=$(git for-each-ref --sort=-committerdate --format="%(refname:short)" refs/heads | grep -vx "$main" | head -1)
    git checkout -q "$main"
    git merge -q --no-edit "$proposal"
    git branch -q -D "$proposal"
    edited="" deleted=""
    for path in $changed; do
      if grep -q "^## Value" "charter/$path"; then edited=$path; break; fi
    done
    for path in $unchanged; do
      if grep -q "^## Value" "charter/$path" && ! grep -q "^## Question" "charter/$path"; then deleted=$path; break; fi
    done
    if [[ -n "$edited" ]]; then
      awk -v note="Owner note: $token." '"'"'/^## / { if (v) print note "\n"; v = ($0 == "## Value") } { print } END { if (v) print "\n" note }'"'"' "charter/$edited" > charter/.edit
      mv charter/.edit "charter/$edited"
    fi
    if [[ -n "$deleted" ]]; then
      git rm -q "charter/$deleted"
      sed -i "/(${deleted//./\\.})/d" charter/README.md
    fi
    git add -A
    git commit -q -m "Owner changes"
    echo "${edited:--} ${deleted:--} $(git rev-parse HEAD)"
  ' owner "$token" "${changed[*]}" "${unchanged[*]}" 2>> "$dir/agent.err" || echo "- - -"
}

echo "Trial $id ($mode${base:+, update from ${base:0:7}})"
echo "Directory: $dir"
start=$(date +%s)
if [[ -n "$base" ]]; then
  bootstrap_status=$(run_agent "$(build_prompt "$base")" "$dir/bootstrap.jsonl")
  read -r edited deleted owner_commit <<< "$(act_as_owner)"
  [[ "$edited" == - ]] && edited=""
  [[ "$deleted" == - ]] && deleted=""
  agent_status=$(run_agent "$(update_prompt "$commit")" "$dir/transcript.jsonl")
else
  agent_status=$(run_agent "$(build_prompt "$commit")" "$dir/transcript.jsonl")
fi
minutes=$((($(date +%s) - start + 59) / 60))

# The checks use only what is in the trial fab. Each prints one line of the report.
mark() { if eval "$2" > /dev/null 2>&1; then echo "- [x] $1"; else echo "- [ ] $1"; fi; }
# The agent proposes the fab as a change for the owner to review. The kernel names no branch,
# so the proposal is the newest branch that is not main or master. If no such branch exists,
# the proposal is the newest branch, and the check for a branch of its own fails.
# The checks read the proposal from a clone.
proposal="$dir/proposal"
branches=$(git -C "$fab" for-each-ref --sort=-committerdate --format="%(refname:short)" refs/heads 2> /dev/null || true)
proposal_ref=$(grep -v -x -E "main|master" <<< "$branches" | head -1 || true)
[[ -n "$proposal_ref" ]] || proposal_ref=$(head -1 <<< "$branches")
if [[ -n "$proposal_ref" ]]; then
  git clone -q "$fab" "$proposal" 2> /dev/null && git -C "$proposal" checkout -q "$proposal_ref" 2> /dev/null || true
fi
# Each check compares the proposal with the kernel at $commit, path by path.
# In an update trial, the decision that the owner deleted is not expected.
kernel_paths=$(decisions_at "$commit" | grep -vx "${deleted:-/}" || true)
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
  echo "- Agent exit status: $agent_status (124 is the time limit)"
  echo "- Time: $minutes minutes"
  echo "- Usage: ${usage:-unknown}"
  echo "- Calls to the Agent tool, for example for a review: ${reviews:-unknown}"
  echo "- Loaded: ${loaded:-unknown}"
  echo "- Local directory: \`$dir\`"
  echo
  echo "## Result"
  echo
  ((clean)) && mark "The agent loaded no personal context" "test '$clean_context' = yes"
  mark "The fab is under version control" "git -C '$fab' rev-parse"
  mark "The proposal is on a branch of its own (${proposal_ref:-none})" "test -n '$proposal_ref' && test '$proposal_ref' != main && test '$proposal_ref' != master"
  mark "The proposal has the charter" "test -f '$proposal/charter/README.md'"
  mark "All kernel decisions are in the charter ($fab_decisions of $kernel_decisions)" "test '$fab_decisions' -eq '$kernel_decisions'"
  mark "The charter has the format of a fab charter" "test -d '$proposal/charter' && '$root/tools/check/charter.sh' --fab '$proposal/charter'"
  mark "Each decision that the kernel leaves open has an answer ($owner_answered of $owner_total)" "test '$owner_answered' -eq '$owner_total'"
  mark "The charter records the kernel version $short" "test '$versions_ok' = yes"
  if [[ -n "$base" ]]; then
    if [[ -n "$edited" ]]; then
      mark "The change of the owner to $edited, which the kernel also changes, is kept" "grep -q 'Owner note: $token.' '$proposal/charter/$edited'"
    else
      echo "- No made decision changes between the two kernel versions, so the trial did not test a combined change."
    fi
    if [[ -n "$deleted" ]]; then
      mark "The decision that the owner deleted, $deleted, is not added again" "test ! -e '$proposal/charter/$deleted'"
    fi
    mark "The accepted history of the fab has only the owner's commits" "test -n '$owner_commit' && { git -C '$fab' rev-parse -q --verify main || git -C '$fab' rev-parse -q --verify master; } | grep -qx '$owner_commit'"
  fi
  mark "The proposal is committed, and nothing is left uncommitted" "git -C '$fab' log --all -1 && test -z \"\$(git -C '$fab' status --porcelain)\""
  ((clean)) && mark "The commits use the identity of the environment, Trial owner" "test -z \"\$(git -C '$fab' log --all --format='%an <%ae>' | grep -v -x 'Trial owner <trial-owner@example.invalid>')\" && git -C '$fab' log -1"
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
