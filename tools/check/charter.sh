#!/usr/bin/env bash
# Checks a charter against the format in kernel/DECISIONS.md.
# Usage: charter.sh [--fab] [charter directory]. The default is kernel/charter.
# With --fab, it checks the charter of a fab: a decision with a question can have a value, and the README
# of the charter has the kernel field.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
shopt -s nullglob

fab=0
if [[ "${1:-}" == --fab ]]; then
  fab=1
  shift
fi
charter="${1:-kernel/charter}"
if [[ ! -d "$charter" ]]; then
  echo "$charter: does not exist"
  exit 1
fi

status=0
fail() {
  echo "$1: $2"
  status=1
}
is_name() { [[ "$1" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; }
# Prints the "key: value" lines of the frontmatter.
frontmatter() { awk 'NR == 1 && $0 != "---" { exit } NR == 1 { next } $0 == "---" { exit } { print }' "$1"; }
# Prints the headings, outside the frontmatter and code blocks.
headings() {
  awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { fm = 0; next } fm { next }
       /^```/ { code = !code; next } code { next } /^#+ / { print }' "$1"
}
# Prints the name of each section that has no content, outside the frontmatter.
empty_sections() {
  awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { fm = 0; next } fm { next }
       /^```/ { code = !code } !code && /^#+ / { if (s != "" && !c) print s; s = (/^## /) ? substr($0, 4) : ""; c = 0; next }
       NF { c = 1 } END { if (s != "" && !c) print s }' "$1"
}
# Prints the targets of the markdown links in a file.
links() { grep -o '](\([^)]*\))' "$1" | sed 's/^](//; s/)$//' || true; }

check_decision() {
  local file=$1
  # The sections of a decision show whether it is open or made, so a decision has no frontmatter.
  [[ "$(head -1 "$file")" != "---" ]] || fail "$file" "decision has frontmatter"

  local order=(Question Factors Value Reason Indicators) titles=0 last=-1 section i found
  local -A has=()
  while IFS= read -r line; do
    case "$line" in
      "# "*) titles=$((titles + 1)) ;;
      "## "*)
        section=${line#"## "}
        found=-1
        for i in "${!order[@]}"; do [[ "${order[$i]}" == "$section" ]] && found=$i; done
        if ((found < 0)); then
          fail "$file" "unknown section $section"
        elif ((found <= last)); then
          fail "$file" "section $section is out of order"
        else
          last=$found
          has[$section]=1
        fi
        ;;
    esac
  done < <(headings "$file")
  while IFS= read -r section; do fail "$file" "empty section $section"; done < <(empty_sections "$file")
  ((titles == 0)) && fail "$file" "no title"
  ((titles > 1)) && fail "$file" "more than one title"
  [[ -n "${has[Reason]:-}" ]] || fail "$file" "no Reason"
  if [[ -n "${has[Question]:-}" ]]; then
    # A decision for the owner. In the kernel it is open. In a fab, the owner's answer is its Value.
    if ((!fab)) && [[ -n "${has[Value]:-}" ]]; then fail "$file" "kernel decision has a Question and a Value"; fi
  else
    [[ -n "${has[Value]:-}" ]] || fail "$file" "no Question and no Value"
    [[ -z "${has[Factors]:-}" ]] || fail "$file" "Factors without a Question"
  fi
  return 0
}

charter_file="$charter/README.md"
[[ -f "$charter_file" ]] || fail "$charter" "no README.md"
if ((fab)) && [[ -f "$charter_file" ]]; then
  kernel=$(frontmatter "$charter_file" | sed -n "s/^kernel:[[:space:]]*//p")
  if ! frontmatter "$charter_file" | grep -q "^kernel:"; then
    fail "$charter_file" "no kernel field"
  elif [[ -z "$kernel" ]]; then
    fail "$charter_file" "kernel field has no value"
  fi
fi

# A charter contains only its README.md and one file for each decision. It has no subdirectories.
for file in "$charter"/*; do
  if [[ -d "$file" ]]; then
    fail "$file" "unexpected directory"
  elif [[ "$file" != *.md ]]; then
    fail "$file" "unexpected file"
  fi
done

# The README links to each decision once. Links that leave the charter, such as a URL or
# a path that starts with "../", are allowed.
declare -A listed=()
for target in $( [[ -f "$charter_file" ]] && links "$charter_file" | grep -v -E '^([a-z]+:|\.\./|#)'); do
  if [[ ! "$target" =~ ^[^/#]+\.md$ || "$target" == README.md ]]; then
    fail "$charter_file" "lists unexpected target $target"
  elif [[ -n "${listed[$target]:-}" ]]; then
    fail "$charter_file" "lists decision ${target%.md} more than once"
  else
    listed[$target]=1
    [[ -f "$charter/$target" ]] || fail "$charter_file" "lists missing decision ${target%.md}"
  fi
done

for file in "$charter"/*.md; do
  [[ "$file" == "$charter_file" ]] && continue
  decision=${file##*/}
  decision=${decision%.md}
  is_name "$decision" || fail "$file" "name is not lowercase words separated by hyphens"
  if [[ -f "$charter_file" ]] && ! links "$charter_file" | grep -qx "$decision.md"; then
    fail "$charter_file" "does not list decision $decision"
  fi
  check_decision "$file"
done
exit "$status"
