# Security and robustness probes

Run the ones that apply to the story. Each probe is a QA script test named after the test case it belongs to, or `SEC-<id>-<n>` if the QA story has no matching row (report those under code review findings / bugs).

Use test accounts and test data only. Never probe production. Never use real personal data.

| Probe | When | How | Expected |
|---|---|---|---|
| **Ownership (IDOR)** | Any page or action that takes a record id | User A opens or posts to user B's record id | Not found (404 or the project's NOT_FOUND); B's record unchanged (check with a helper) |
| **Role restriction** | Staff/admin pages and actions | Sign in as the wrong role; open the URL and call the action | Redirect or 403; action returns FORBIDDEN; nothing changes |
| **Signed out** | Every protected page and action | No session; open the URL, call the action | Redirect to login / 401; nothing changes |
| **Double submit** | Any create or state change | `Promise.all([click(), click()])`, or two contexts at once | Exactly one row / one reference / one state change |
| **Validation** | Every form and action input | Empty, too long, boundary values, wrong format, unknown extra fields | Inline error / VALIDATION error; nothing saved |
| **Upload checks** | File uploads | Max size + 1 byte; wrong extension; right extension with wrong content | Refused with the right message; nothing stored |
| **Rate limit: codes** | OTP, password, PIN, verification code | Submit wrong codes repeatedly (stay within the project's documented limit + 2) | Locked out or slowed down after the limit; a correct code afterwards is still refused during lockout |
| **Rate limit: messages** | Anything that sends SMS/email/notifications | Trigger it repeatedly | Throttled after the limit; no message flood |
| **Session expiry** | Signed-in flows | Expire or delete the session cookie mid-flow, then submit | Redirect to login; no partial save; input kept if the project promises it |
| **Script injection** | Free-text fields shown back to users | Enter `<script>alert(1)</script>` and `"><img src=x onerror=alert(1)>` | Shown as text, nothing executes (listen for `dialog` events) |
| **Data leaks** | Error pages, URLs, API responses | Trigger errors; read URLs and JSON | No stack traces, no personal data in URLs or errors, no fields outside the public shape |
| **Audit** | Status changes, decisions | Do the action, read the audit log as admin | One row with who, when, what, reason |

Notes:
- If the project has no documented rate limit for codes or messages, **that is a finding** (Medium, or High for login/OTP), not a pass.
- Listen for dialogs in injection tests: `page.on("dialog", d => { executed = true; d.dismiss(); })`, then assert `executed === false`.
- Keep probes short and deterministic; they are evidence, not a pen test.
