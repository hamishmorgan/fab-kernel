#!/usr/bin/env bash
# Reports words that mark status or time. See "Evergreen" in CONTRIBUTING.md.
# The check ignores text in double quotes or backticks, so that files can quote the words.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

pattern="\b(currently|for now|not yet|planned|at the moment|TODO|FIXME)\b"
status=0
while IFS= read -r file; do
  # The backticks are literal: the pattern removes text in backticks.
  # shellcheck disable=SC2016
  if sed -E 's/"[^"]*"//g; s/`[^`]*`//g' "$file" | grep -n -i -E "$pattern" | sed "s|^|$file:|"; then
    status=1
  fi
done < <(git ls-files)
exit "$status"
