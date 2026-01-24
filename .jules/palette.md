## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-12-19 - Actionable CLI Error Hints

**Learning:** Generic error messages (e.g., "Error: 401 Unauthorized") leave users guessing about the fix. Adding specific, colored hints (e.g., "Hint: Please check your API key") transforms a stopping block into a quick fix.
**Action:** When handling CLI errors, pattern match on known error classes (`ConfigurationError`, `AuthenticationError`) to provide context-aware, actionable next steps alongside the error message.
