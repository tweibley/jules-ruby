## 2025-10-18 - Async::HTTP::Internet Usage

**Learning:** `Async::HTTP::Internet.new` is instantiated for every request in `JulesRuby::Client#request`, which likely prevents connection keep-alive/pooling.
**Action:** A significant future optimization would be to reuse the `Async::HTTP::Internet` instance, but this requires careful management of the `Async` reactor lifecycle since the current implementation wraps each request in its own `Async { ... }.wait` block.

## 2025-12-18 - Failed Optimization: Connection Reuse

**Learning:** Attempted to reuse `Async::HTTP::Internet` in `JulesRuby::Client` to enable connection pooling. This failed because `JulesRuby::Client#request` wraps each call in a new `Async` reactor (`Async { ... }.wait`). Sockets are tied to the reactor they were created in; reusing them in a subsequent transient reactor causes errors or fails to work. Additionally, reusing the client instance makes `JulesRuby::Client` thread-unsafe.
**Action:** Do not attempt connection pooling unless the entire application architecture changes to use a persistent reactor or `JulesRuby::Client` is refactored to be purely async (returning Tasks instead of blocking).

## 2025-12-18 - URI.parse vs String Interpolation in Client

**Learning:** `URI.parse` was identified as a significant bottleneck in `JulesRuby::Client#build_url` (approx 16x slower than interpolation). Since `build_url` is called for every request, and most requests have empty params (e.g. strict REST paths), skipping the parse step for the empty-params case yields a massive speedup on the hot path.
**Action:** Prefer string interpolation for URL construction when components are known to be safe/normalized and query parameters are absent. Only fallback to `URI` library when complex merging or query string encoding is strictly necessary.
