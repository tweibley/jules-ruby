## 2025-02-01 - Enforcing HTTPS in Client Configuration

**Vulnerability:** The client allowed `http://` base URLs by default, which could lead to accidental API key leakage if a user configured an insecure endpoint.
**Learning:** Default configurations in libraries should be "secure by default" and explicitly block insecure protocols unless deliberately bypassed. Users might not realize `base_url` can be insecure.
**Prevention:** Added strict validation in `JulesRuby::Client` to enforce HTTPS for `base_url`, with exceptions only for local development (`localhost`, `127.0.0.1`, `[::1]`) or explicit opt-in via `JulesRuby::Configuration`.
