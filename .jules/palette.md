## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-12-19 - Actionable CLI Errors

**Learning:** Generic "Error: message" output in the CLI leaves users stranded, especially for configuration issues like missing API keys. Users shouldn't have to guess or consult docs for common setup errors.
**Action:** Enhance CLI error handlers to distinguish between error types (like `ConfigurationError`) and provide colored, actionable "Tips" (e.g., "Set JULES_API_KEY") alongside the error message.
