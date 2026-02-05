## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2026-02-05 - Actionable CLI Errors

**Learning:** Generic "Error: message" output in CLI tools often leaves users guessing about the solution. Adding color-coded prefixes (Red for errors, Blue for hints) and specific actionable advice for common errors (like checking env vars for Auth errors) significantly reduces frustration.
**Action:** Implemented specific error handling in the base CLI class to intercept known exceptions (`AuthenticationError`, `RateLimitError`) and display context-aware hints while preserving machine-readable JSON output.
