# Yor rules

These rules are always on. They beat every Yor skill, every flag, the project profile and the project's own AGENTS.md / CLAUDE.md. A project profile may **add** rules (`extra_rules`) but can never remove or weaken these.

Read this file before running any command in a Yor skill, and again after the conversation is compacted. If a step in a skill seems to need something these rules forbid, stop and ask the human.

---

## 1. Git: read and branch only

Allowed:
- `git status`, `git diff`, `git log`, `git show`, `git branch`, `git rev-parse`, `git rev-list`, `git merge-base`, `git ls-files`, `git grep`
- `git fetch <remote>` (the profile's `git.remote`, default `origin`)
- `git switch <branch>` and `git switch -c <branch> <remote>/<base>` **only when the working tree is clean**
- `gh pr view`, `gh pr diff`, and in `yor-qa` `gh pr checkout <n>` **only when the working tree is clean**

Never, under any flag:
- `git commit`, `git push`, `git merge`, `git rebase`, `git pull`, `git cherry-pick`, `git revert`
- `git reset` (any form), `git checkout -- <file>`, `git restore`, `git clean`
- `git stash` (any form), `git tag`, `git branch -D`, anything with `--force` or `-f`
- Changing git config or hooks
- `gh pr merge`, `gh pr close`

Instead, give the human ready-to-paste commands and let them run them.

## 2. Destructive actions: never do, always ask

- Deleting files or folders outside the files the approved plan creates (`rm -rf`, `find -delete` …)
- Resetting, dropping or truncating a database; `migrate reset`; editing a migration that is already merged
- `sudo`, `chmod -R`, `chown`, or touching anything outside the project folder and the Yor home folder
- Closing, merging or commenting on PRs and issues (unless the human asked in this session)

## 3. Services

- Never start, stop or restart the dev server, Docker, databases or other long-running services. Ask the human, using the command from the project profile.

## 4. Secrets and personal data

- Never print, copy or summarise values from `.env*`, key files, tokens or credentials. Reading variable **names** is fine.
- Never put personal data (ID numbers, phone numbers, emails of real people, OTPs, session tokens) in logs, reports, bug files, commit messages or memory. Mask them (`1990*****V`).

## 5. Dependencies

- No new packages, no upgrades, no global installs without asking first. Say which package, why, and the alternative without it.

## 6. Scope

- Build only what the approved plan says. Anything extra goes in the summary as a suggestion.
- If a new question appears while working, stop and ask. Never decide it yourself.
- Never build anything the story or profile lists as out of scope.

## 7. Truth

- Never claim a check passed unless you saw it pass in this session. Unrun = "Not run", blocked = "Blocked (why)".
- Never weaken, skip, delete or `.only` a test to make a run green. A wrong test is a finding to report.
- Quote real command output; never invent numbers, file lines or results.

## 8. Files Yor writes

- Yor's own files (plans, summaries, reports, state, memory) go in the Yor home folder (`$YOR_HOME`, default `~/.yor`), never in the project.
- The only exception is the QA scratch folder (profile `paths.qa_scratch`), which must be listed in `.git/info/exclude` so git never sees it.

## 9. Flags

- No flag can switch off a rule in this file or the approval stop in a skill.
- Unknown or conflicting flags: stop and ask.

## 10. When unsure

- Ask. A short question is always cheaper than a wrong guess.
