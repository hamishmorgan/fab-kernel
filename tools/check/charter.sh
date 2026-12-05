#!/usr/bin/env bash
# Checks a charter against the format in kernel/CLAUSES.md.
# Usage: charter.sh [--fab] [charter directory]. The default is kernel/charter.
# With --fab, it checks the charter of a fab: clauses have a source, open clauses can
# have a value, the owner can add clauses, and the README of the charter has the kernel field.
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

check_clause() {
  local file=$1 strength="" source="" key value
  while IFS=: read -r key value; do
    value="${value#"${value%%[![:space:]]*}"}"
    case "$key" in
      strength) strength=$value ;;
      source) if ((fab)); then source=$value; else fail "$file" "unexpected frontmatter field source"; fi ;;
      *) fail "$file" "unexpected frontmatter field $key" ;;
    esac
  done < <(frontmatter "$file")
  if ((fab)) && [[ -z "$strength" ]]; then
    # A clause that the owner added has no strength and no source.
    [[ -z "$source" ]] || fail "$file" "source without strength"
  else
    case "$strength" in
      open | recommended) ;;
      "") fail "$file" "no strength" ;;
      *) fail "$file" "invalid strength $strength" ;;
    esac
    if ((fab)) && [[ -z "$source" ]]; then fail "$file" "no source"; fi
  fi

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
  if [[ "$strength" == open ]]; then
    [[ -n "${has[Question]:-}" ]] || fail "$file" "open clause has no Question"
    if ((!fab)) && [[ -n "${has[Value]:-}" ]]; then fail "$file" "open clause has a Value"; fi
  else
    [[ -n "${has[Value]:-}" ]] || fail "$file" "no Value"
    [[ -z "${has[Question]:-}" && -z "${has[Factors]:-}" ]] || fail "$file" "clause that is not open has a Question or Factors"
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

# A charter contains only its README.md and one directory for each area.
for file in "$charter"/*; do
  [[ -d "$file" || "$file" == "$charter_file" ]] || fail "$file" "unexpected file"
done

for target in $( [[ -f "$charter_file" ]] && links "$charter_file" | grep -E "^[^/]+/README\.md$"); do
  [[ -f "$charter/$target" ]] || fail "$charter_file" "lists missing area ${target%%/*}"
done

for area_dir in "$charter"/*/; do
  area_dir=${area_dir%/}
  area=${area_dir##*/}
  is_name "$area" || fail "$area_dir" "name is not lowercase words separated by hyphens"
  if [[ -f "$charter_file" ]] && ! links "$charter_file" | grep -qx "$area/README.md"; then
    fail "$charter_file" "does not list area $area"
  fi
  for nested in "$area_dir"/*/; do fail "${nested%/}" "nested directory"; done
  for file in "$area_dir"/*; do
    [[ -d "$file" || "$file" == *.md ]] || fail "$file" "unexpected file"
  done

  area_file="$area_dir/README.md"
  if [[ ! -f "$area_file" ]]; then
    fail "$area_dir" "no README.md"
    continue
  fi
  for target in $(links "$area_file"); do
    [[ -f "$area_dir/$target" ]] || fail "$area_file" "lists missing clause ${target%.md}"
  done
  for file in "$area_dir"/*.md; do
    [[ "$file" == "$area_file" ]] && continue
    clause=${file##*/}
    clause=${clause%.md}
    is_name "$clause" || fail "$file" "name is not lowercase words separated by hyphens"
    links "$area_file" | grep -qx "$clause.md" || fail "$area_file" "does not list clause $clause"
    check_clause "$file"
  done
done
exit "$status"
