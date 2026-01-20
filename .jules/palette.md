## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2024-12-19 - Actionable CLI Errors

**Learning:** CLI users often face configuration or authentication errors without clear next steps (e.g., just "AuthenticationError"). Adding color-coded labels ("Error", "Tip") and specific actionable hints (e.g., "Check JULES_API_KEY") transforms a blocker into a quick fix.
**Action:** When designing CLI error handlers, always map specific exception classes to "Tip" messages that guide the user to the solution.
