## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2025-05-18 - Actionable CLI Error Hints

**Learning:** Users often encounter configuration or authentication errors when first setting up the CLI. Generic error messages like "Invalid API key" are technically correct but don't guide the user to the solution (e.g., checking `.env` or running `config`).
**Action:** Enhanced `JulesRuby::Commands::Base#error_exit` to provide specific, actionable tips for common error types (Authentication, Configuration, NotFound, RateLimit), using color to distinguish the tip from the error message.
