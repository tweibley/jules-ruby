## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2024-05-22 - Actionable CLI Errors

**Learning:** Generic error messages (e.g., "API key is required") block users without telling them *how* to fix it.
**Action:** Enhance CLI error handlers to provide copy-pasteable hints (like `export JULES_API_KEY=...`) for common configuration errors, using colors to distinguish the error from the solution.
