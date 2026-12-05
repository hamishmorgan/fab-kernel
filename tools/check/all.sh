#!/usr/bin/env bash
# Runs the same checks as CI. Markdown lint and the link check run only if
# markdownlint-cli2 and lychee are installed.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

status=0
run() {
  echo "== $1"
  shift
  "$@" || status=1
}
optional() {
  if command -v "$2" > /dev/null; then
    run "$@"
  else
    echo "== $1: skipped, $2 is not installed"
  fi
}

run "kernel structure" tools/check/kernel-structure.sh
run "evergreen words" tools/check/evergreen.sh
optional "markdown lint" markdownlint-cli2 "**/*.md"
optional "links" lychee --no-progress --config lychee.toml "./**/*.md"
exit "$status"
