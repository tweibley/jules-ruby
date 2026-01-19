## 2025-01-28 - Enforcing HTTPS in Client

**Vulnerability:** The `JulesRuby::Client` allowed `http` URLs for `base_url` configuration, potentially allowing API keys to be transmitted in plaintext if a user inadvertently configured an insecure endpoint.
**Learning:** Configuration validation often focuses on presence of values (like API keys) but misses semantic security checks (like protocol enforcement). Even with `https` as a default, explicit overrides can weaken security.
**Prevention:** Implemented strict protocol enforcement in `JulesRuby::Client#validate_secure_connection!`, requiring `https` for all remote hosts while permitting `http` only for local loopback addresses (localhost, 127.0.0.1, [::1]) to support development workflows.
