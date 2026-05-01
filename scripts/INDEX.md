# scripts

## Purpose

Automation scripts for project scaffolding, validation, and maintenance. All scripts are portable bash and work on macOS (BSD) and Linux.

## Files

- `./create-index.sh` — Generates an INDEX.md skeleton for a given directory, auto-detecting existing files
- `./new-repo.sh` — Scaffolds a new sub-repo with INDEX.md, .gitignore, and registers it in REGISTRY.md
- `./new-file.sh` — Creates a new file with 200-line-limit header and updates the parent INDEX.md
- `./validate.sh` — Checks structural rules: file line counts, INDEX.md presence, REGISTRY.md completeness
- `./new-decision.sh` — Generates a new ADR file from template with auto-incremented ID
- `./new-journal.sh` — Generates a new journal entry from template with auto-incremented ID
- `./new-deliberation.sh` — Generates a new deliberation log from template with auto-incremented ID
- `./update-timeline.sh` — Scans all log directories and regenerates docs/TIMELINE.md
- `./supersede-decision.sh` — Deprecates an old ADR and links it to its replacement, updating AUTHORITY.md and TIMELINE.md
- `./check-conflicts.sh` — Scans for document conflicts: duplicate topics, deprecated authorities, orphaned references
- `./check-writing.sh` — Checks documents for self-contained writing quality: banned phrases, bare links, undefined acronyms, missing Background
- `./validate-handoff.sh` — Validates HANDOFF.md for completeness (all fields filled), freshness, self-contained language, and valid file references
- `./rollback-decision.sh` — Cascade-deprecates an ADR and all ADRs that depend on it (direct + transitive), updates AUTHORITY.md and TIMELINE.md, creates a journal entry
- `./show-decision-tree.sh` — Visualizes the dependency graph of all active ADRs as an ASCII tree to assess blast radius before changes
- `./session-start.sh` — Registers a new session in sessions/ACTIVE.md and checks for conflicts with other active sessions
- `./session-claim.sh` — Claims a file or directory for a session in sessions/CLAIMS.md, preventing simultaneous edits
- `./session-end.sh` — Ends a session by releasing all claims and marking status as completed in sessions/ACTIVE.md
- `./session-broadcast.sh` — Appends a change entry to sessions/CHANGELOG.md, notifying other sessions of significant changes
- `./session-sync.sh` — Shows CHANGELOG.md entries from other sessions since last sync, highlighting conflicts with claimed paths
- `./activate-roles.sh` — Looks up roles/ROUTING.md for a task type and outputs activated role files with combined review checklist
- `./role-review.sh` — Generates a pre-filled role review file for a task type, or validates a completed review for unresolved critical issues
- `./verify.sh` — Runs a configurable verification pipeline (typecheck, lint, test, build) per sub-repo, auto-detecting project type
- `./verify-config.json` — Defines the verification pipeline per sub-repo: which commands to run, in what order, with timeout per step
- `./verify-report.sh` — Generates a verification report in docs/reviews/ from verify.sh output, linked to a role-based review
- `./update-dashboard.sh` — Regenerates DASHBOARD.md at project root from all project sources (prd.json, sessions, timeline, reviews, decisions, health checks)
- `./reminders.sh` — User-facing CLI entrypoint for Apple Reminders CRUD operations backed by the reminders-cli service

## Dependencies

- `../REGISTRY.md` — Read and updated by new-repo.sh; read by validate.sh
- `../templates/INDEX-TEMPLATE.md` — Reference template used by create-index.sh

## Related

- `../setup.sh` — Root-level setup script that initializes all sub-repos
- `../templates/` — Template files used by these scripts
