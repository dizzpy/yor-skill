# Verify checks (Phase 5)

All commands come from the project profile (`commands.*`). An empty command = "not configured": write that in the results table and move on. Never invent a command or install a tool without asking (rules.md §5).

Record every check in the summary's results table with the **real** result: ✅ pass, ❌ fail (what), ⏭ Not run (why), ⛔ Blocked (why). Run each command the short way (yor-setup.md §9): full log to a file, result to the chat.

## The change (use these commands wherever a check says "the diff")

Yor never commits, so the work is **uncommitted**. `git diff <remote>/<base>...` compares commits only and shows nothing. Use:

```bash
B=<remote>/<base>
git diff --merge-base --stat $B                      # edited files, committed or not
git ls-files --others --exclude-standard             # new files (git diff does not list them)
```

Full text of the change, new files included:

```bash
{ git diff --merge-base $B; git ls-files --others --exclude-standard -z | xargs -0 -I{} git diff --no-index -- /dev/null {}; }
```

If both lists are empty after a build, something is wrong: stop and find out. An empty diff never counts as a pass.

## Checks

1. **Static**: `lint` and `typecheck`.
2. **Unit**: `unit` with `{paths}` = the folders/files you created or changed.
3. **Story e2e**: `e2e` with `{spec}` = the spec the QA story names and `{grep}` = `<tc_prefix>` (e.g. `TC-2.5`).
   - App not running → ask the human to start `commands.dev_server` and wait. Never start it yourself.
   - `--skip-e2e` → ⏭ "Not run (skipped by flag)".
4. **Regression** (affected areas from the Phase 2 impact list, not the whole suite). With a code graph: `affected` for the changed symbols → the tests that cover them. Without one: search the test folders for imports of the changed modules and for the routes you changed. More than about 10 e2e specs → run the unit tests and tell the human the full suite (`commands.e2e_all`) is worth running before merge; do not run a slow full suite unasked.
5. **Security**
   - `audit`: high and above must be explained.
   - `secret_scan`: pipe the full change into it, e.g. `{ …full change… } | gitleaks stdin --no-banner --redact`. Any hit = stop and tell the human. If the profile's command scans **commits** (`gitleaks detect`, `gitleaks git`, `--log-opts`), it cannot see uncommitted work: mark ⏭ "Not run (command scans commits only)" and give the human the new line for the profile: `secret_scan: "gitleaks stdin --no-banner --redact"`.
   - Search the diff yourself for hardcoded tokens/keys, request data in `console.log` / `print`, personal data in logs or error messages, routes or actions without an authorization check.
6. **Accessibility**, only if `testing.a11y: axe` and e2e can run: an axe scan of each new screen, from the QA scratch folder (not the project's suite unless the story asks). Report violations with impact "serious" or "critical".
   ```ts
   import AxeBuilder from "@axe-core/playwright";
   const results = await new AxeBuilder({ page }).analyze();
   ```
   Not installed → ask before adding it; otherwise ⏭ "Not run (axe not installed)".
7. **Queries**, each new or changed one: filter and sort columns have an index; only needed fields are selected; no query inside a loop (N+1); lists are paginated with a max page size.
8. **Migration**: `migrate_status` is clean. Among the changed files in `<paths.migrations>`, `git diff --merge-base --name-status $B -- <paths.migrations>` never shows `M`, `D` or `R` (a merged migration was edited); the new migration is in the new-files list. Flag destructive steps in the migration notes.
9. **Diff vs plan**: only the files in the plan, plus docs you had to update. Anything else → explain or remove. No hardcoded user-facing text where the project uses message files. Search the full change for leftovers:
   ```bash
   { …full change… } | grep -nE '^\+.*(console\.log|debugger|TODO[^(]|\.only\()' || true
   ```
10. **Fresh review** (skip with `--quick`): a reviewer sub-agent that did **not** build the code, on the **same model as you**, not a cheaper one. Give it **paths and commands, not pasted text**: the project root, the approved plan, the full-change command above, `engineering-standards.md`, the project's AGENTS.md, and `rules.md`. It is read only: no edits, no switching branches. It returns only findings, as `severity | file:line | finding`, most severe first. Fix every real Critical/High finding and re-run the affected checks; list Medium/Low in the summary.
11. **Look at it**, if a browser tool is available: open the main screen at each `testing.viewports` width (and each theme), compare with the design if available, and note what you saw in one line per screen.
