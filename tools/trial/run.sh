#!/usr/bin/env bash
# Runs one trial: an agent bootstraps a trial fab from one kernel version.
# Usage: run.sh [--no-issue] [kernel ref]. The default ref is main. The ref must be on GitHub.
#
# Environment:
#   FAB_TRIAL_AGENT    the agent command. It gets the prompt as its last argument.
#   FAB_TRIAL_TIMEOUT  the time limit for the agent, as for timeout(1). The default is 30m.
#   FAB_TRIAL_DIR      the directory for trials. The default is ~/.cache/fab-trials.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
root=$PWD

issue=1
if [[ "${1:-}" == --no-issue ]]; then
  issue=0
  shift
fi
ref=${1:-main}
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
commit=$(gh api "repos/$repo/commits/$ref" --jq .sha)
short=${commit:0:7}

id="trial-$short-$(date -u +%Y%m%d-%H%M%S)"
dir="${FAB_TRIAL_DIR:-$HOME/.cache/fab-trials}/$id"
fab="$dir/fab"
mkdir -p "$fab"
cp tools/trial/answers.md "$dir/answers.md"

prompt="Build a fab in this directory from the kernel at
https://github.com/$repo/blob/$commit/kernel/KERNEL.md
Read that file first and follow it.

This is a trial. The owner is not present. The owner's answers are in $dir/answers.md.
If you need a decision that the answers do not give, stop, and say which decision you need."

# The agent runs without permission prompts, because nobody is present to answer them.
# It runs as the current user, so run trials only on a machine where that is acceptable.
read -r -a agent <<< "${FAB_TRIAL_AGENT:-claude -p --output-format stream-json --verbose --permission-mode bypassPermissions}"
echo "Trial $id"
echo "Directory: $dir"
start=$(date +%s)
set +e
(cd "$fab" && timeout "${FAB_TRIAL_TIMEOUT:-30m}" "${agent[@]}" "$prompt") > "$dir/transcript.jsonl" 2> "$dir/agent.err"
agent_status=$?
set -e
minutes=$((($(date +%s) - start + 59) / 60))

# The checks use only what is in the trial fab. Each prints one line of the report.
mark() { if eval "$2" > /dev/null 2>&1; then echo "- [x] $1"; else echo "- [ ] $1"; fi; }
git fetch -q origin "$commit"
kernel_clauses=$(git ls-tree -r --name-only "$commit" kernel/charter | grep -c -v "README.md$")
fab_clauses=$( [[ -d "$fab/charter" ]] && find "$fab/charter" -name '*.md' ! -name README.md | wc -l || echo 0)
open_total=$(git grep -l "^strength: open" "$commit" -- kernel/charter | wc -l)
open_answered=$( [[ -d "$fab/charter" ]] && grep -rl '^strength: open' "$fab/charter" | xargs -r grep -l '^## Value' | wc -l || echo 0)
# The last result event of the transcript. Its result can have many lines.
last_result() { jq -s -r "map(select(.type == \"result\")) | last | $1" "$dir/transcript.jsonl" 2> /dev/null || true; }
result=$(last_result '.result // empty')
usage=$(last_result 'if . == null then empty else "\(.num_turns // "?") turns, \(.usage.output_tokens // "?") output tokens, cost if billed by the API: \((.total_cost_usd // 0) * 100 | round / 100) USD" end')

{
  echo "## Trial"
  echo
  echo "- Kernel: [\`$short\`](https://github.com/$repo/tree/$commit/kernel) (\`$ref\`)"
  echo "- Agent: \`${agent[*]}\`"
  echo "- Agent exit status: $agent_status (124 is the time limit)"
  echo "- Time: $minutes minutes"
  echo "- Usage: ${usage:-unknown}"
  echo "- Local directory: \`$dir\`"
  echo
  echo "## Result"
  echo
  mark "The fab is under version control" "git -C '$fab' rev-parse"
  mark "The charter is in the fab" "test -f '$fab/charter/README.md'"
  mark "All kernel clauses are in the charter ($fab_clauses of $kernel_clauses)" "test '$fab_clauses' -ge '$kernel_clauses'"
  mark "The charter has the format of a fab charter" "'$root/tools/check/charter.sh' --fab '$fab/charter'"
  mark "All open clauses have an answer ($open_answered of $open_total)" "test '$open_answered' -ge '$open_total'"
  mark "The charter is committed, and nothing is left uncommitted" "git -C '$fab' log -1 && test -z \"\$(git -C '$fab' status --porcelain)\""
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
  gh issue create --label trial --title "Trial of $short: $(grep -c '^- \[x\]' "$dir/report.md") of $(grep -c '^- \[.\]' "$dir/report.md") checks" --body-file "$dir/report.md"
fi
