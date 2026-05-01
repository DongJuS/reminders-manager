# reminders-manager

Local macOS schedule management app built around Apple Reminders.

## Product Goal

This project manages personal schedules by reading, creating, updating, completing,
and deleting reminders from the Reminders app, including iCloud-synced lists that
are visible on this Mac.

## Initial Scope

- Read reminder lists and reminder items from Apple Reminders
- Create new reminders with title, notes, due date, and target list
- Update existing reminders, including completion state
- Delete reminders safely with clear user intent
- Support a practical daily-planning workflow for personal task management

## Platform Constraints

- macOS only
- Must work against the user's local Reminders app data
- Must handle Automation or app-access permission failures explicitly
- Must preserve clear boundaries between template code and project-specific code

## First Delivery Targets

1. Establish a reliable Reminders access layer for list and item retrieval
2. Add create, update, complete, and delete operations
3. Expose the workflow through a simple local interface such as a CLI or local service
4. Verify CRUD behavior against real reminder lists on this machine

## Project Structure

- `./prd.json` — product requirements and Ralph Loop stories
- `./CLAUDE.md` — project policy entry point
- `./policies/` — detailed workflow and structure rules
- `./repos/` — implementation sub-repos for shared types, services, and configuration
- `./docs/` — decisions, journals, deliberations, reviews, and reference docs

## Next Step

Start by refining `prd.json`, then implement the Reminders access strategy with
small verifiable slices.
