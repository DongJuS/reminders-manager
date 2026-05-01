#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APPLE_SCRIPT="$SCRIPT_DIR/reminders.applescript"
RS=$'\x1e'
US=$'\x1f'

die() { echo "Error: $*" >&2; exit 1; }
require_value() { [ $# -ge 2 ] || die "Missing value for $1"; }

run_script() {
  local out status
  # We capture stderr to detect permission issues or other AppleScript errors
  out=$(osascript "$APPLE_SCRIPT" "$@" 2>&1) || status=$?
  if [ "${status:-0}" -ne 0 ]; then
    if echo "$out" | grep -q "not allowed to send Apple events"; then
      die "Permission Error: This app is not authorized to control Reminders. Please grant Automation permission in System Settings > Privacy & Security."
    else
      die "AppleScript Error: $out"
    fi
  fi
  echo "$out"
}

records_to_json() {
  local raw="${1:-}"
  [ -z "$raw" ] && { printf '[]\n'; return; }
  printf '%s' "$raw" | jq -R -s --arg rs "$RS" --arg us "$US" '
    split($rs)
    | map(select(length > 0) | split($us))
    | map({
        id: .[0],
        title: .[1],
        notes: .[2],
        completed: (.[3] == "true"),
        dueDate: (if .[4] == "" then null else .[4] end),
        list: .[5]
      })'
}

single_record_to_json() {
  records_to_json "${1:-}" | jq '.[0]'
}

list_names_to_json() {
  local raw="${1:-}"
  [ -z "$raw" ] && { printf '[]\n'; return; }
  printf '%s' "$raw" | jq -R -s --arg rs "$RS" 'split($rs) | map(select(length > 0) | {name: .})'
}

parse_kv_args() {
  POSITIONAL=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --list) require_value "$@"; LIST_NAME="$2"; shift 2 ;;
      --title) require_value "$@"; TITLE="$2"; shift 2 ;;
      --notes) require_value "$@"; NOTES="$2"; shift 2 ;;
      --due) require_value "$@"; DUE_DATE="$2"; shift 2 ;;
      --clear-due) CLEAR_DUE="true"; shift ;;
      --id) require_value "$@"; REMINDER_ID="$2"; shift 2 ;;
      --completed|--value) require_value "$@"; COMPLETED_VALUE="$2"; shift 2 ;;
      *) POSITIONAL+=("$1"); shift ;;
    esac
  done
}

COMMAND="${1:-}"
[ -n "$COMMAND" ] || die "Usage: reminders.sh <lists|items|create|update|complete|delete> [options]"
shift || true

LIST_NAME="__KEEP__"
TITLE="__KEEP__"
NOTES="__KEEP__"
DUE_DATE="__KEEP__"
CLEAR_DUE="false"
REMINDER_ID=""
COMPLETED_VALUE="__KEEP__"

parse_kv_args "$@"
[ "$CLEAR_DUE" = "true" ] && DUE_DATE=""

case "$COMMAND" in
  lists)
    raw=""
    if ! raw="$(run_script lists)"; then exit 1; fi
    list_names_to_json "$raw"
    ;;
  items)
    raw=""
    [ "$LIST_NAME" = "__KEEP__" ] && LIST_NAME=""
    if ! raw="$(run_script items "$LIST_NAME")"; then exit 1; fi
    records_to_json "$raw"
    ;;
  create)
    [ "$LIST_NAME" != "__KEEP__" ] && [ -n "$LIST_NAME" ] || die "--list is required for create"
    [ "$TITLE" != "__KEEP__" ] || die "--title is required for create"
    [ "$NOTES" = "__KEEP__" ] && NOTES=""
    [ "$DUE_DATE" = "__KEEP__" ] && DUE_DATE=""
    raw=""
    if ! raw="$(run_script create "$LIST_NAME" "$TITLE" "$NOTES" "$DUE_DATE")"; then exit 1; fi
    single_record_to_json "$raw"
    ;;
  update)
    [ -n "$REMINDER_ID" ] || die "--id is required for update"
    raw=""
    if ! raw="$(run_script update "$REMINDER_ID" "$TITLE" "$NOTES" "$DUE_DATE" "$COMPLETED_VALUE" "$LIST_NAME")"; then exit 1; fi
    single_record_to_json "$raw"
    ;;
  complete)
    [ -n "$REMINDER_ID" ] || die "--id is required for complete"
    [ "$COMPLETED_VALUE" = "__KEEP__" ] && COMPLETED_VALUE="true"
    raw=""
    if ! raw="$(run_script complete "$REMINDER_ID" "$COMPLETED_VALUE")"; then exit 1; fi
    single_record_to_json "$raw"
    ;;
  delete)
    [ -n "$REMINDER_ID" ] || die "--id is required for delete"
    raw=""
    if ! raw="$(run_script delete "$REMINDER_ID")"; then exit 1; fi
    single_record_to_json "$raw"
    ;;
  *)
    die "Unknown command: $COMMAND"
    ;;
esac
