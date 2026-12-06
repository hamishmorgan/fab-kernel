#!/usr/bin/env bash
# Reviews one change, as the decision independent-review describes.
# Usage: review.sh <base ref> <head ref> <goal file>
#
# It starts one reviewer for each lens in lenses/, in parallel. Each reviewer is an agent that
# did not make the change. It gets the diff, the goal, and the repository at the head ref, and
# nothing else from the maker. It has only tools that read files.
#
# Output: the findings as markdown, on stdout. Exit status: 0 if no reviewer has a finding,
# 1 if a reviewer has a finding, 2 if a reviewer did not finish.
#
# Environment:
#   FAB_REVIEW_AGENT   the agent command. The default is claude.
#   FAB_REVIEW_MODEL   the model. The default is claude-opus-5-5.
#   FAB_REVIEW_BUDGET  the maximum cost of each reviewer, in US dollars. The default is 5.
set -euo pipefail

if (($# != 3)); then
  echo "Usage: $0 <base ref> <head ref> <goal file>" >&2
  exit 2
fi
base=$1 head=$2 goal_file=$3
here=$(cd "$(dirname "$0")" && pwd)
cd "$(git rev-parse --show-toplevel)"

agent=${FAB_REVIEW_AGENT:-claude}
model=${FAB_REVIEW_MODEL:-claude-opus-5-5}
budget=${FAB_REVIEW_BUDGET:-5}

if [[ "$(git rev-parse HEAD)" != "$(git rev-parse "$head^{commit}")" ]]; then
  echo "The checkout is not at $head. The reviewer reads the repository, so check out $head first." >&2
  exit 2
fi
goal=$(cat "$goal_file")
if [[ -z "${goal//[[:space:]]/}" ]]; then
  echo "The goal is empty." >&2
  exit 2
fi
diff=$(git diff "$(git merge-base "$base" "$head")" "$head")
if [[ -z "$diff" ]]; then
  echo "The change is empty." >&2
  exit 2
fi

schema='{"type":"object","properties":{"findings":{"type":"array","items":{"type":"object","properties":{"file":{"type":"string"},"line":{"type":"integer"},"problem":{"type":"string"},"fix":{"type":"string"}},"required":["file","problem","fix"]}}},"required":["findings"]}'

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

review() {
  local lens=$1 name prompt
  name=$(basename "$lens" .md)
  prompt="You review one change to this repository. You did not make the change. Read only. Do not try to change files.

$(cat "$lens")

Report only real problems that your lens finds, each with a file, a line if there is one, the problem, and a concrete fix. If you find no problem, report no findings. Do not report preferences, and do not report problems outside your lens.

## Goal of the change

$goal

## The change

\`\`\`diff
$diff
\`\`\`"
  # --restricted removes the tools that run commands, ignores settings files, and keeps the file tools
  # in the checkout. With --tools, the reviewer has only tools that read. The prompt goes on stdin, because a long diff
  # is too long for one argument.
  "$agent" -p --restricted --strict-mcp-config --tools Read,Grep,Glob --permission-prompts none \
    --model "$model" --max-budget-usd "$budget" --output-format json --json-schema "$schema" \
    > "$out/$name.json" 2> "$out/$name.err" <<< "$prompt" || true
}

lenses=("$here"/lenses/*.md)
for lens in "${lenses[@]}"; do review "$lens" & done
wait

status=0
for lens in "${lenses[@]}"; do
  name=$(basename "$lens" .md)
  if ! findings=$(jq -ec '(if type == "array" then .[] | select(.type == "result") else . end) | .structured_output.findings // empty' "$out/$name.json" 2> /dev/null); then
    echo "### $name: the reviewer did not finish"
    echo
    tail -5 "$out/$name.err" | sed 's/^/    /'
    echo
    status=2
    continue
  fi
  count=$(jq length <<< "$findings")
  echo "### $name: $count finding(s)"
  echo
  jq -r '.[] | "- `\(.file)\(if .line then ":\(.line)" else "" end)`: \(.problem) Fix: \(.fix)"' <<< "$findings"
  echo
  if ((count > 0 && status == 0)); then status=1; fi
done
exit "$status"
