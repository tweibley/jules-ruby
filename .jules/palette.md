## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2026-02-06 - Actionable CLI Errors

**Learning:** Generic "Error: message" outputs in CLI often leave users guessing the solution (e.g., checking environment variables vs. correcting a typo).
**Action:** Implemented a pattern of mapping specific error classes to actionable hints (e.g., "Check your .env file") and using color coding (Red for error, Blue for tips) to guide users toward the fix immediately.
