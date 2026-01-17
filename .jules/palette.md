## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-05-23 - CLI Error Hints

**Learning:** Generic error messages in CLI (e.g., "API key required") are correct but not actionable enough for new users. Adding specific "Hint:" sections with copy-pasteable commands (like `export JULES_API_KEY=...`) reduces friction significantly.
**Action:** Implement `error_hint` method in CLI base classes to map specific error types to actionable next steps.
