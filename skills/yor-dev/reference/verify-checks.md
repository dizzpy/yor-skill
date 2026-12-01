# Verify checks (Phase 5)

All commands come from the project profile (`commands.*`). An empty command = "not configured": write that in the results table and move on. Never invent a command or install a tool without asking (rules.md §5).

Record every check in the summary's results table with the **real** result: ✅ pass, ❌ fail (what), ⏭ Not run (why), ⛔ Blocked (why).

## 1. Static

```bash
<commands.lint>
<commands.typecheck>
```

## 2. Unit tests for what you touched

`<commands.unit>` with `{paths}` = the folders/files you created or changed.

## 3. Story e2e

`<commands.e2e>` with `{spec}` = the spec the QA story names and `{grep}` = `<tc_prefix>` (e.g. `TC-2.5`).
- App not running → ask the human to start `commands.dev_server` and wait. Never start it yourself.
- `--skip-e2e` → ⏭ "Not run (skipped by flag)".

## 4. Regression (affected areas only)

From the Phase 2 impact list:
- With a code graph: `affected` for the changed symbols/files → the test files that cover them.
- Without one: search the test folders for imports of the changed modules and for the routes you changed.

Run those unit tests and e2e specs. If the impact list is large (more than about 10 specs), run the unit tests and tell the human the full e2e suite (`commands.e2e_all`) is worth running before merge; do not run a slow full suite unasked.

## 5. Security

```bash
<commands.audit>        # dependency vulnerabilities; high and above must be explained
<commands.secret_scan>  # with {base} = the base branch; any hit = stop and tell the human
```

Also search the diff yourself for: hardcoded tokens/keys, `console.log` / `print` of request data, personal data in logs or error messages, routes or actions without an authorization check.

## 6. Accessibility

Only if `testing.a11y: axe` and e2e can run. For each new screen, a short check (in the QA scratch folder, not in the project's test suite unless the story asks):

```ts
import AxeBuilder from "@axe-core/playwright";
const results = await new AxeBuilder({ page }).analyze();
// report violations with impact "serious" or "critical"
```

If `@axe-core/playwright` is not installed, ask before adding it; otherwise mark ⏭ "Not run (axe not installed)".

## 7. Queries

For each new or changed query:
- Filter and sort columns have an index (check the schema/migration).
- Only needed fields are selected.
- No query inside a loop (N+1).
- Lists are paginated with a max page size.

If the DB is reachable and the project allows it, an `EXPLAIN` on the main new query is a bonus, not required.

## 8. Migration

- `<commands.migrate_status>` is clean.
- The migration folder has a **new** migration; `git diff <remote>/<base>... --name-status -- <paths.migrations>` shows only `A` (added), never `M` on an existing migration.
- Destructive steps are flagged in the summary's migration notes.

## 9. Diff vs plan

```bash
git diff --stat <remote>/<base>...
git diff <remote>/<base>... | grep -nE "console\.log|debugger|TODO[^(]|\.only\(" || true
```

- Only the files in the plan (plus docs you had to update). Anything else → explain or remove.
- No hardcoded user-facing text where the project uses message files.

## 10. Fresh review

A reviewer sub-agent that did **not** build the code gets: the approved plan, `git diff <remote>/<base>...`, engineering-standards.md, the project's AGENTS.md, and rules.md. It returns findings as `severity | file:line | finding`, ordered by severity. It must not edit files.

Fix every real Critical/High finding and re-run the affected checks. List Medium/Low in the summary.

## 11. Look at it

With a browser tool: open the main screen at each `testing.viewports` width (and each theme if the project has themes), and compare with the design if available. Note what you saw in one line per screen.
