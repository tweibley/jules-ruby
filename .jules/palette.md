## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2026-01-28 - Actionable CLI Errors

**Learning:** Generic "Error: message" outputs in CLI leave users guessing about the solution. Adding a distinct "Hint:" line with specific guidance (e.g., checking .env for auth errors) converts a blocker into a quick fix.
**Action:** Enhance CLI error handlers to catch specific exception types and print actionable `Hint:` messages in a different color (blue).
