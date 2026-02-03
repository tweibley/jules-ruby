## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-05-02 - CLI Error Hints

**Learning:** CLI users seeing `AuthenticationError` or `ConfigurationError` often need immediate, actionable guidance (e.g., "check .env file") rather than just the error name.
**Action:** Enhance `error_exit` to pair specific error classes with "Tip:" lines in blue, distinct from the red error message, to guide users toward the fix without cluttering machine-readable JSON output.
