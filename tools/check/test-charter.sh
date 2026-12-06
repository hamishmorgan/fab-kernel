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

# expect <expected error text, or "" for no error> <change to make, as shell commands>
expect() {
  local want=$1 change=$2 out
  rm -rf "$tmp/c"
  cp -r "$sample" "$tmp/c"
  (cd "$tmp/c" && eval "$change")
  if out=$("$check" "$tmp/c" 2>&1); then
    if [[ -n "$want" ]]; then
      echo "FAIL: no error for: $change"
      failures=$((failures + 1))
    fi
  elif [[ -z "$want" ]]; then
    echo "FAIL: unexpected error for: $change"
    echo "$out"
    failures=$((failures + 1))
  elif [[ "$out" != *"$want"* ]]; then
    echo "FAIL: expected \"$want\" for: $change"
    echo "$out"
    failures=$((failures + 1))
  fi
}

expect "c: no README.md" 'rm README.md'
expect "does not list decision levels" 'sed -i "/levels.md/d" README.md'
expect "lists missing decision gone" 'echo "3. [Gone](gone.md)" >> README.md'
expect "unexpected directory" 'mkdir sub'
expect "lists unexpected target sub/x.md" 'echo "3. [X](sub/x.md)" >> README.md'
expect "lists unexpected target README.md" 'echo "3. [Self](README.md)" >> README.md'
expect "lists unexpected target ./levels.md" 'sed -i "s/(levels.md)/(.\/levels.md)/" README.md'
expect "lists unexpected target levels.md#value" 'sed -i "s/(levels.md)/(levels.md#value)/" README.md'
expect "lists decision levels more than once" 'echo "3. [Levels](levels.md)" >> README.md'
expect "" 'echo "See [the site](https://example.invalid), [the order](#charter), and [the notes](../notes.md)." >> README.md'
expect "lists missing decision levels" 'rm levels.md'
expect "not lowercase words" 'mv levels.md Levels.md && sed -i "s/levels.md/Levels.md/" README.md'
expect "decision has frontmatter" 'sed -i "1s/^/---\nx: y\n---\n\n/" levels.md'
expect "does not exist" 'cd .. && rm -rf c'
expect "does not list decision stray" 'printf -- "# Stray\n\n## Value\n\nA value.\n\n## Reason\n\nA reason.\n" > stray.md'
expect "unexpected file" 'touch notes.txt'
expect "empty section Reason" 'sed -i "/^## Reason$/,/^## /{/^[^#]/d}" levels.md'
expect "more than one title" 'sed -i "s/^## Reason$/# Other\n\n## Reason/" levels.md'
expect "unknown section Notes" 'sed -i "s/^## Indicators$/## Notes/" levels.md'
expect "out of order" 'sed -i "s/^## Value$/## TEMP/; s/^## Reason$/## Value/; s/^## TEMP$/## Reason/" levels.md'
expect "no Question and no Value" 'sed -i "/^## Value$/,/^A value\.$/d" levels.md'
expect "no Reason" 'sed -i "/^## Reason$/,/^A reason\.$/d" levels.md'
expect "kernel decision has a Question and a Value" 'sed -i "s/^## Value$/## Question\n\nA question?\n\n## Value/" levels.md'
expect "Factors without a Question" 'sed -i "/^## Question$/,/^A question?$/d" mechanism.md'
expect "kernel decision has a Question and a Value" 'sed -i "s/^## Reason$/## Value\n\nA value.\n\n## Reason/" mechanism.md'

# Fab mode. The fab sample is the kernel sample after sync: the README of the charter
# has the kernel field.
make_fab() {
  sed -i "1s/^/---\nkernel: abc123\n---\n\n/" README.md
}

# expect_fab <expected error text, or "" for no error> <change to make>
expect_fab() {
  local want=$1 change=$2 out
  rm -rf "$tmp/c"
  cp -r "$sample" "$tmp/c"
  (cd "$tmp/c" && make_fab && eval "$change")
  if out=$("$check" --fab "$tmp/c" 2>&1); then
    if [[ -n "$want" ]]; then
      echo "FAIL: no error in fab mode for: $change"
      failures=$((failures + 1))
    fi
  elif [[ -z "$want" ]]; then
    echo "FAIL: unexpected error in fab mode for: $change"
    echo "$out"
    failures=$((failures + 1))
  elif [[ "$out" != *"$want"* ]]; then
    echo "FAIL: expected \"$want\" in fab mode for: $change"
    echo "$out"
    failures=$((failures + 1))
  fi
}

expect_fab "" 'true'
expect_fab "" 'echo "See [the notes](../notes.md)." >> README.md'
expect_fab "" 'sed -i "s/^## Reason$/## Value\n\nAn answer.\n\n## Reason/" mechanism.md'
expect_fab "" 'printf "# Owner decision\n\n## Value\n\nA value.\n\n## Reason\n\nA reason.\n" > owner.md && echo "3. [Owner](owner.md)" >> README.md'
expect_fab "no kernel field" 'sed -i "/^kernel:/d" README.md'
expect_fab "kernel field has no value" 'sed -i "s/^kernel:.*/kernel:/" README.md'
expect_fab "empty section Value" 'sed -i "s/^## Reason$/## Value\n\n## Reason/" mechanism.md'
expect_fab "no Question and no Value" 'sed -i "/^## Value$/,/^A value\.$/d" levels.md'

if ((failures)); then
  echo "$failures test(s) failed"
  exit 1
fi
