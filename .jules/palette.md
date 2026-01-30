## 2024-05-22 - CLI Error UX

**Learning:** Developers often miss actionable next steps when CLI commands fail with generic error messages.
**Action:** Enhance `error_exit` to use color (Red for error, Blue for hints) and map specific error classes (like `AuthenticationError`) to concrete, actionable guidance (e.g., "Check JULES_API_KEY").
