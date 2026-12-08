# After updating

Steps for the project's own content after a playbook update, newest first. Most releases need none.
Do the steps of every version newer than the one you came from, in their own PR. Ask the user before a step marked BREAKING, and show a preview first.

## 0.48.0

- Migrations are gone. Nothing to do: the update removes `.agents/migrations/`, the migration skill and the `migrated` line in `.agents/playbook.lock`.
- The GitHub setup is now a guide (`github-setup`). A project that already has its workflows keeps it as adopted: nothing to do.
- `playbook-check` now runs `sh .agents/scripts/docs-check.sh` on every PR. If it fails, shorten the README or the named sentences.
