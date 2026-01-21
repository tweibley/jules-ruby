## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-12-19 - Actionable CLI Error Hints

**Learning:** Generic "Error: message" output in CLI tools leaves users guessing about solutions for common configuration or auth issues. Thor's `shell.set_color` is available in `Base` classes but requires accessing the `shell` object explicitly.
**Action:** Enhance CLI `error_exit` to inspect exception types and append specific, actionable tips (e.g., "Check your API key") in a different color, improving self-service debugging.
