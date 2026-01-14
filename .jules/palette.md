## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.
## 2026-01-14 - Actionable Error Messages

**Learning:** Providing specific, copy-pasteable instructions for common configuration errors (like missing API keys) significantly improves the developer experience. However, implementation requires checking for the specific error class () and ensuring formatting is skipped for JSON output ().
**Action:** When improving error messages, always check the output format to avoid breaking machine parsability, and verify that exception classes are loaded () when working in base classes.
## 2026-01-14 - Actionable Error Messages

**Learning:** Providing specific, copy-pasteable instructions for common configuration errors (like missing API keys) significantly improves the developer experience. However, implementation requires checking for the specific error class (`JulesRuby::ConfigurationError`) and ensuring formatting is skipped for JSON output (`--format=json`).
**Action:** When improving error messages, always check the output format to avoid breaking machine parsability, and verify that exception classes are loaded (`require_relative`) when working in base classes.
