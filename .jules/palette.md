## 2024-05-22 - Actionable Error Messages

**Learning:** Users often encounter configuration errors (missing API keys) or rate limits. Adding specific, actionable tips (e.g., "Check your .env file") alongside the error message significantly reduces frustration and debugging time.
**Action:** When handling errors in CLI commands, always check for specific error types (Auth, Config, RateLimit) and append a helpful "Tip" in a distinct color (blue/cyan) to guide the user toward a solution.
