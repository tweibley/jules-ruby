## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-05-21 - Actionable CLI Errors

**Learning:** Generic error messages in CLI tools often leave users guessing. Grouping common exceptions (Auth, NotFound) and mapping them to specific "Tip" messages with visual distinction (Blue vs Red) significantly improves the developer experience without changing the underlying error logic.
**Action:** Apply this pattern to other CLI commands or libraries where errors are common but solutions are predictable.
