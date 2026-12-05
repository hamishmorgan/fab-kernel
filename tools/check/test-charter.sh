#!/usr/bin/env bash
# Tests charter.sh. The sample charter must pass. Each case changes a copy of
# the sample charter in one way, and charter.sh must report the expected error.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

sample=tools/check/testdata/charter
check=tools/check/charter.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failures=0

if ! out=$("$check" "$sample" 2>&1); then
  echo "FAIL: the sample charter does not pass:"
  echo "$out"
  failures=$((failures + 1))
fi

# expect <expected error text> <change to make, as shell commands>
expect() {
  local want=$1 change=$2 out
  rm -rf "$tmp/c"
  cp -r "$sample" "$tmp/c"
  (cd "$tmp/c" && eval "$change")
  if out=$("$check" "$tmp/c" 2>&1); then
    echo "FAIL: no error for: $change"
    failures=$((failures + 1))
  elif [[ "$out" != *"$want"* ]]; then
    echo "FAIL: expected \"$want\" for: $change"
    echo "$out"
    failures=$((failures + 1))
  fi
}

expect "c: no README.md" 'rm README.md'
expect "does not list area trust" 'sed -i "/trust/d" README.md'
expect "lists missing area gone" 'echo "2. [Gone](gone/README.md)" >> README.md'
expect "trust: no README.md" 'rm trust/README.md'
expect "nested directory" 'mkdir trust/sub && cp trust/levels.md trust/sub/'
expect "does not list clause levels" 'sed -i "/levels.md/d" trust/README.md'
expect "lists missing clause levels" 'rm trust/levels.md'
expect "not lowercase words" 'mv trust/levels.md trust/Levels.md && sed -i "s/levels.md/Levels.md/" trust/README.md'
expect "no strength" 'sed -i "/^strength:/d" trust/levels.md'
expect "invalid strength" 'sed -i "s/^strength: default/strength: strong/" trust/levels.md'
expect "unexpected frontmatter field source" 'sed -i "s/^strength: default/strength: default\nsource: abc123/" trust/levels.md'
expect "more than one title" 'sed -i "s/^## Reason$/# Other\n\n## Reason/" trust/levels.md'
expect "unknown section Notes" 'sed -i "s/^## Indicators$/## Notes/" trust/levels.md'
expect "out of order" 'sed -i "s/^## Value$/## TEMP/; s/^## Reason$/## Value/; s/^## TEMP$/## Reason/" trust/levels.md'
expect "no Value" 'sed -i "/^## Value$/,/^A value\.$/d" trust/levels.md'
expect "no Reason" 'sed -i "/^## Reason$/,/^A reason\.$/d" trust/levels.md'
expect "has a Question" 'sed -i "s/^## Value$/## Question\n\nA question?\n\n## Value/" trust/levels.md'
expect "no Question" 'sed -i "/^## Question$/,/^A question?$/d" trust/mechanism.md'
expect "open clause has a Value" 'sed -i "s/^## Reason$/## Value\n\nA value.\n\n## Reason/" trust/mechanism.md'

if ((failures)); then
  echo "$failures test(s) failed"
  exit 1
fi
