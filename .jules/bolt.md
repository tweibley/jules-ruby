## 2025-10-18 - Async::HTTP::Internet Usage

**Learning:** `Async::HTTP::Internet.new` is instantiated for every request in `JulesRuby::Client#request`, which likely prevents connection keep-alive/pooling.
**Action:** A significant future optimization would be to reuse the `Async::HTTP::Internet` instance, but this requires careful management of the `Async` reactor lifecycle since the current implementation wraps each request in its own `Async { ... }.wait` block.

## 2025-12-18 - Failed Optimization: Connection Reuse

**Learning:** Attempted to reuse `Async::HTTP::Internet` in `JulesRuby::Client` to enable connection pooling. This failed because `JulesRuby::Client#request` wraps each call in a new `Async` reactor (`Async { ... }.wait`). Sockets are tied to the reactor they were created in; reusing them in a subsequent transient reactor causes errors or fails to work. Additionally, reusing the client instance makes `JulesRuby::Client` thread-unsafe.
**Action:** Do not attempt connection pooling unless the entire application architecture changes to use a persistent reactor or `JulesRuby::Client` is refactored to be purely async (returning Tasks instead of blocking).

## 2025-05-19 - URI Behavior with Empty Params

**Learning:** When optimizing `build_url` to skip `URI.parse` for empty params, care must be taken with params that compact to empty (e.g., `{ foo: nil }`). The original `URI` based code produced a trailing `?` in this case because `URI.encode_www_form({})` returns `""` and `uri.query = ""` results in a `?`.
**Action:** When bypassing `URI` parsing for optimization, ensure behavior for "effectively empty" inputs matches the original implementation exactly, or explicitly test that the difference (e.g., missing trailing `?`) is acceptable. In this case, I chose to only optimize strictly empty `params` to avoid behavior change.
