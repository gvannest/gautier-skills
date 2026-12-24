#!/bin/bash
# Checks that a harness, with its real global instructions and installed skill,
# answers each question in cases.txt with the expected kind of visual.
#
#   ./run.sh <freehand|codex|claude>
#
# Cases run in parallel in an empty folder. Each uses your own subscription.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$(mktemp -d)"
HARNESS="${1:-}"

ask() {
  case "$HARNESS" in
    freehand) freehand -p "$1" ;;
    codex) codex exec --ephemeral --skip-git-repo-check -s workspace-write "$1" ;;
    claude) claude -p --no-session-persistence "$1" ;;
  esac
}

has_table() { grep -qE '^ *\|[ :|-]*---' "$1"; }

# The first diagram's type, else "table", else "none". The skill names image
# files by type, such as sequence-oauth-login.svg.
kind() {
  local type
  type="$(grep -oE '/(sequence|state|flowchart|er|gantt|timeline|swimlanes)-[^/ )"]*\.(svg|png|html)' "$1" | head -1)"
  if [ -n "$type" ]; then type="${type#/}"; echo "${type%%-*}"; return; fi
  type="$(awk 'on && NF && $1 !~ /^%%/ {print $1; exit} /^ *```mermaid/ {on=1}' "$1")"
  case "$type" in
    sequenceDiagram) echo sequence ;;
    stateDiagram*) echo state ;;
    flowchart|graph) echo flowchart ;;
    erDiagram) echo er ;;
    "") has_table "$1" && echo table || echo none ;;
    *) echo "$type" ;;
  esac
}

case "$HARNESS" in freehand|codex|claude) ;; *) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;; esac

mkdir "$OUT/work" && cd "$OUT/work" || exit 1
n=0
while IFS= read -r line; do
  n=$((n + 1))
  ask "${line#* | }" </dev/null >"$OUT/$n.md" 2>"$OUT/$n.log" &
done <"$HERE/cases.txt"
wait

n=0; failed=0
while IFS= read -r line; do
  n=$((n + 1)); want="${line%% | *}"; got="$(kind "$OUT/$n.md")"
  # A comparison may add a diagram, as long as it has its table.
  [ "$want" = table ] && has_table "$OUT/$n.md" && got=table
  [ -s "$OUT/$n.md" ] || got="no reply"
  if [ "$got" = "$want" ]; then mark=PASS; else mark=FAIL; failed=$((failed + 1)); fi
  printf '%s  want %-9s got %-9s %s\n' "$mark" "$want" "$got" "$(echo "${line#* | }" | cut -c1-70)"
done <"$HERE/cases.txt"
echo "$((n - failed))/$n passed on $HARNESS; replies in $OUT"
[ "$failed" -eq 0 ]
