// Claude Code PostToolUse hook: shortens the output of test, lint and build commands that SUCCEEDED.
// Failed commands never reach this hook, so a failure is always shown in full.
// Check it: node guards/shorten-output.mjs --test
import assert from "node:assert/strict";

// Matches one command that IS a check, not one that only mentions "test" or "build" (cat tests/a.js).
const CHECK = /^(\w+=\S*\s+)*((npm|pnpm|yarn|bun)\s+(run\s+)?(test|lint|typecheck|build|audit|e2e)(:[\w:-]+)?|((npx|bunx|pnpm exec|yarn)\s+)?(jest|vitest|playwright test|cypress run|eslint|tsc)|(python3?\s+-m\s+)?pytest|node\s+--test|(go|cargo|dotnet)\s+(test|build)|make\s+(test|lint|build))(?=\s|$)/;
const HARMLESS = /^(cd|echo|export)(\s|$)/;

// Every part of the command must be a check or harmless, so file contents are never cut.
function isCheck(command) {
  const parts = command.split(/&&|\|\||[;|\n]/).map((p) => p.trim()).filter(Boolean);
  return parts.some((p) => CHECK.test(p)) && parts.every((p) => CHECK.test(p) || HARMLESS.test(p));
}
const NOTABLE = /not ok|\bfail|error|warn|skip|flaky|✖|✗|✘|×/i;
const KEEP_LAST = 20, KEEP_NOTABLE = 30, MIN_LINES = 60;

export function shorten(command, text) {
  const lines = text.split("\n");
  if (!isCheck(command) || lines.length < MIN_LINES) return null;
  const head = lines.slice(0, -KEEP_LAST);
  const notable = head.filter((l) => NOTABLE.test(l));
  const more = notable.length - KEEP_NOTABLE;
  return [
    `[yor: shortened ${lines.length} lines to the notable ones and the last ${KEEP_LAST}]`,
    ...notable.slice(0, KEEP_NOTABLE),
    ...(more > 0 ? [`[yor: ${more} more notable lines hidden; run again with the output sent to a file to see them]`] : []),
    ...lines.slice(-KEEP_LAST),
  ].join("\n");
}

if (process.argv.includes("--test")) {
  const long = [...Array(100)].map((_, i) => (i === 5 ? "✖ TC-1 failed" : `✔ test ${i}`)).join("\n");
  const out = shorten("npm test", long);
  assert.ok(out.split("\n").length < 30 && out.includes("✖ TC-1 failed") && out.endsWith("✔ test 99"));
  assert.match(shorten("npm test", "warn\n".repeat(200)), /more notable lines hidden/);
  assert.equal(shorten("npm test", "ok"), null);
  for (const c of ["cat src/app.js", "cat tests/booking.test.js", "git diff -- test/", "grep -rn build src", "npm test && cat tests/a.js"])
    assert.equal(shorten(c, long), null, c);
  for (const c of ["npm run test:unit -- src", "cd app && npx jest", "CI=1 pnpm build", "npx tsc --noEmit 2>&1", "python -m pytest", "npx playwright test e2e/a.spec.ts"])
    assert.ok(shorten(c, long), c);
  console.log("shorten-output: ok");
} else {
  let raw = "";
  for await (const chunk of process.stdin) raw += chunk;
  const { tool_input, tool_response } = JSON.parse(raw);
  const stdout = typeof tool_response?.stdout === "string" ? shorten(tool_input?.command ?? "", tool_response.stdout) : null;
  if (stdout) console.log(JSON.stringify({ hookSpecificOutput: { hookEventName: "PostToolUse", updatedToolOutput: { ...tool_response, stdout } } }));
}
