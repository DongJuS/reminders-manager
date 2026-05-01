# reminders-cli

## Purpose

Apple Reminders CRUD service implemented with AppleScript and exposed through a
small CLI-oriented shell wrapper.

## Files

- `./reminders.applescript` — action dispatcher that talks to the Reminders app
- `./reminders.sh` — validates CLI inputs, invokes AppleScript, and formats JSON output

## Dependencies

- `../../core/` — shared conventions used by all services in this repository
- `../../../scripts/reminders.sh` — thin root-level entrypoint for the service CLI

## Related

- `../example-service/` — reference service structure from the template
- `../../../docs/decisions/` — architecture decisions for the chosen integration approach
