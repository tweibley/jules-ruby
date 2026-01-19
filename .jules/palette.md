## 2024-01-19 - Actionable CLI Error Hints

**Learning:** Users often struggle with cryptic error messages like "API key is required" without knowing how to fix it (e.g., which env var to set).
**Action:** Implemented `error_hint` in `JulesRuby::Commands::Base` to map specific exception classes to actionable "Tip: ..." messages. This pattern can be extended to other errors in the future to improve self-service debugging.
