# Running tests for QA

Commands, URLs and helper paths come from the project profile. The examples below use Playwright because it is the most common; adapt the same steps to the project's runner (Cypress, pytest + Playwright, etc.).

## Setup facts to check first

- The app URL is `commands.app_url`. The e2e config usually reuses a running server: ask the human to start `commands.dev_server`; never start it yourself.
- Read `testing.e2e_workers_note` and the e2e config before running anything. If the project limits workers, respect it.
- Run one browser project (e.g. `--project=chromium`) unless you are testing a browser-specific bug.
- Read the helpers in `testing.e2e_helpers` (login, sessions, test data). Use them instead of clicking through login for every test.
- Find elements by role and label using text from the project's message files, never by hardcoded strings or CSS classes.

## The project's checks

```bash
<commands.lint> && <commands.typecheck>
<commands.unit>      # {paths} = changed module paths
<commands.e2e>       # {spec} = the story's spec, {grep} = <tc_prefix>
```

## QA's own checks (never committed)

They live in `<paths.qa_scratch>/story-<id>/` (default `.yor-qa/`). Make sure the folder name is in `.git/info/exclude` first. Run them with a QA config that reuses the project's config but points at the scratch folder.

If `<paths.qa_scratch>/playwright.qa.config.ts` does not exist, create it:

```ts
import base from "../playwright.config";
import { defineConfig } from "@playwright/test";

export default defineConfig({
  ...base,
  testDir: ".",
  reporter: [["list"], ["html", { outputFolder: "./playwright-report", open: "never" }]],
  use: { ...base.use, screenshot: "only-on-failure", trace: "retain-on-failure" },
});
```

(If the project's config has global setup/teardown, keep it: add `globalSetup` / `globalTeardown` with paths relative to the scratch folder.)

```bash
npx playwright test -c <qa_scratch>/playwright.qa.config.ts <qa_scratch>/story-<id> --project=chromium
```

Script skeleton:

```ts
import { expect, test } from "@playwright/test";
// import the project's message file and helpers, e.g.:
// import en from "@/messages/en.json";
// import { signInAs } from "../../e2e/helpers/db";

test("TC-<id>-003 <scenario from the QA row>", async ({ page, context, baseURL }) => {
  // 1. preconditions from the QA row (create data with helpers)
  // 2. sign in with a helper
  // 3. steps from the QA row
  // 4. assert the Expected Result exactly (status, message, error code)
});
```

## Layout and language checks

- Viewports: `page.setViewportSize({ width, height })` for each `testing.viewports` width.
- Themes: `page.emulateMedia({ colorScheme: "dark" })`, or the project's theme toggle/class if it does not follow the system.
- Locales: each `testing.locales` route prefix or setting.
- No horizontal scroll: `expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true)`.
- Untranslated keys: look for raw message keys (e.g. `booking.cancel.title`) in the page text for non-default locales.

## Evidence

Screenshots: `<qa_scratch>/story-<id>/screenshots/<TC>-<desc>.png`. Link them from the report and the bug file by path. Copy the ones referenced by bugs into `$YOR_HOME/projects/<slug>/reports/story-<id>/screenshots/` so the report keeps them after the scratch folder is cleaned.
