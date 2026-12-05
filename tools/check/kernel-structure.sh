#!/usr/bin/env bash
# Checks the rules for kernel/ in CONTRIBUTING.md that a script can check:
# markdown files only, and no agent instruction files.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
shopt -s nocasematch

status=0
while IFS= read -r file; do
  case "$file" in
    */AGENTS.md | */AGENTS.*.md | */CLAUDE.md | */CLAUDE.*.md)
      echo "$file: agent instruction file in kernel/"
      status=1
      ;;
    *.md) ;;
    *)
      echo "$file: not a markdown file"
      status=1
      ;;
  esac
done < <(git ls-files kernel)
exit "$status"
