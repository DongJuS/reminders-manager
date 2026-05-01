# templates

## Purpose

Reusable templates for project conventions. Used by automation scripts to generate standardized files across the repository.

## Files

- `./INDEX-TEMPLATE.md` — Reference template for INDEX.md files; defines the standard sections every directory index must contain
- `./PROJECT-CLAUDE.md` — Active-project CLAUDE template copied into spawned repos so project work does not inherit template-source warnings

## Dependencies

- _None_

## Related

- `../scripts/` — Automation scripts that consume these templates (e.g., `create-index.sh`)
- `../../ralph/scripts/new-project.sh` — Ralph dev-project generator that copies the active-project CLAUDE template into cloned repos
