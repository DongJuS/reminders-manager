#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SERVICE_CLI="$ROOT_DIR/repos/services/reminders-cli/reminders.sh"

if [ ! -x "$SERVICE_CLI" ]; then
  echo "Error: service CLI not found at $SERVICE_CLI" >&2
  exit 1
fi

"$SERVICE_CLI" "$@"
