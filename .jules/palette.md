## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2026-01-29 - CLI Input Normalization

**Learning:** Users often default to short `owner/repo` syntax for sources, forgetting the required `sources/github/` prefix. This is a common pattern where the tool should "meet the user where they are" rather than enforcing strict input formats.
**Action:** Implemented input normalization in the CLI to automatically expand `owner/repo` to `sources/github/owner/repo` if the prefix is missing, improving ergonomics without breaking existing scripts.
