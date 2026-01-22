## 2024-05-24 - Actionable Error Messages

**Learning:** Developers often encounter configuration errors when first setting up the CLI (e.g., missing API key). By default, `Thor`'s error output is plain and easy to miss.
**Action:** Implemented a pattern in `JulesRuby::Commands::Base#error_exit` that detects specific error types (`ConfigurationError`, `AuthenticationError`) and prints a colored "Hint:" message with actionable steps (e.g., "Check that JULES_API_KEY is set"). This turns a frustration point into a self-service fix.

**Code Pattern:**
```ruby
warn "#{shell.set_color('Error:', :red)} #{error.message}"
if error.is_a?(SpecificError)
  warn shell.set_color("Hint: Do X to fix this.", :blue)
end
```
