# Changelog

## [0.4.2] - 2026-12-12

_Changes since `b4e005a59f6d2fa0c8c02c27cd88e923ceb8b5b8`_

### Bug Fixes

- fix(package): ship only packages and standard docs (#2) (`5ba00d0`)

### Other Changes

- ci: source the local registry env.sh when present (`e009d90`)
- build: moonfmt output is canonical for generated code (`fe5956a`)
- chore: bump opraying/effect to latest local version (`42019ab`)
- docs: update BUILD.md effect dependency to opraying/effect@0.7.0 (`cfbbf32`)
- docs: unify AGENTS.md to standard mbt-* template (`ed7ce53`)
- docs: add Hand-written sources map to README (`bef6bd2`)
- chore: manage generated bindings via mbt-generated submodule and tracked symlinks (`4effdb1`)
- docs: rewrite the README around scripts, design, and an example (`3a53d04`)

## [0.4.1] - 2026-12-12

_Changes since `b4e005a59f6d2fa0c8c02c27cd88e923ceb8b5b8`_

### Other Changes

- ci: source the local registry env.sh when present (`e009d90`)
- build: moonfmt output is canonical for generated code (`fe5956a`)
- chore: bump opraying/effect to latest local version (`42019ab`)
- docs: update BUILD.md effect dependency to opraying/effect@0.7.0 (`cfbbf32`)
- docs: unify AGENTS.md to standard mbt-* template (`ed7ce53`)
- docs: add Hand-written sources map to README (`bef6bd2`)
- chore: manage generated bindings via mbt-generated submodule and tracked symlinks (`4effdb1`)
- docs: rewrite the README around scripts, design, and an example (`3a53d04`)

All notable changes to `opraying/playwright` are documented in this file.

## v0.4.1 — 2026-11-30

### Fixed
- **Strict mode violations fail immediately**: `Locator::expect_visible`, `expect_hidden`, `expect_text`, `expect_contains_text`, `expect_value`, and `expect_attribute` (`Playwright/expect.mbt`) no longer poll a multi-match locator until `timeout_ms`. They fail on the first attempt with `PlaywrightError::Failure(name="Error", message="expect failed [<label>]: strict mode violation: locator resolved to N elements")`, as upstream Playwright does. Before, the same condition surfaced as `PlaywrightError::Timeout` after the whole retry window (5 s by default). Strict mode violations raised by `playwright-core` itself inside a probe are not retried either.

### Added
- **Firefox and WebKit E2E**: `Playwright/browser_e2e_test.mbt` runs on the engine named by `PLAYWRIGHT_E2E_ENGINE` (`chromium` by default, `firefox`, `webkit`); Firefox and WebKit use the builds `playwright-core install` put under `PLAYWRIGHT_BROWSERS_PATH`.

## v0.4.0 — 2026-11-29

### Breaking
- **Strict-mode assertions on `Locator::expect_*`**: Removed implicit `.first()` from `expect_visible`, `expect_hidden`, `expect_text`, `expect_contains_text`, `expect_value`, and `expect_attribute` (`Playwright/expect.mbt`). Locators resolving to multiple elements now fail with `"strict mode violation: locator resolved to N elements"` until disambiguated with `.first()` / `.nth(...)`.

### Changed
- **Dependency alignment**: Updated to `opraying/effect@0.7.0`.

## v0.3.2 — 2026-11-29

### Fixed
- **Visible warning on unhandled `route_scoped` failures**: `Page::route_scoped` and `BrowserContext::route_scoped` now emit `console.warn("[opraying/playwright] route_scoped handler error:", ...)` when handler errors occur and `on_error` is `None`, avoiding silent failure swallowing.

### Changed
- **Dependency alignment**: Updated to `opraying/effect@0.6.0`.
- **Strict CI callability gate**: `scripts/ci.sh` now fails if `check-callability.mjs` is missing unless `SKIP_CALLABILITY=1`.

## v0.3.1 — 2026-11-29

### Fixed
- **Safe `route_scoped` failure handling**: `Page::route_scoped` and `BrowserContext::route_scoped` now accept `on_error? : (@Errors.PlaywrightError) -> Unit`, catch handler failures / rejected promises via `route_safe_promise`, and best-effort abort the intercepted route instead of crashing Node with `ERR_UNHANDLED_REJECTION`.
- **Wall-clock expectation timing & invalid selector fail-fast**: `retry_until` in `Playwright/expect.mbt` now tracks elapsed time with `@ffi.now_ms()` (`Date.now()`) and re-fails immediately on selector syntax errors instead of polling until `timeout_ms`.
- **Browser binary discovery**: `find_chromium_executable(headless~ : Bool = true)` now skips `chrome-headless-shell` when `headless=false` and sorts `chromium-<rev>` directories by numeric revision descending (`1208 > 999`).
- **E2E listener ordering**: `Playwright/browser_e2e_test.mbt` now forks `wait_for_response` before `click()`.

### Changed
- **Dependency alignment**: Updated to `opraying/effect@0.5.0`.

## v0.3.0 — 2026-11-29

### Added
- **Screenshots, PDF & binary bodies**: `ScreenshotType`, `ClipRect`, `ScreenshotOptions`, `PdfOptions`, `Page::{screenshot, pdf}`, `Locator::screenshot`, `Response::body` returning immutable copied `Bytes` (`new Uint8Array(v)`).
- **Cookies, storage state, headers & permissions**: `SameSite`, `Cookie`, `StorageStateOptions`, `Browser::contexts`, `BrowserContext::{pages, cookies, add_cookies, clear_cookies, storage_state_json, grant_permissions, clear_permissions, add_init_script, set_extra_http_headers}`, `Page::{add_init_script, set_extra_http_headers}`, `Request::all_headers`, `Response::all_headers`, `ContextOptions.{storage_state, permissions, extra_http_headers}`.
- **Waiting & retrying assertions**: `WaitForFunctionOptions`, `Page::{wait_for_url, wait_for_request, wait_for_response, wait_for_function}`, `Frame::{wait_for_url, wait_for_function}`, `Locator::{set_input_files, all, all_inner_texts, all_text_contents, expect_visible, expect_hidden, expect_text, expect_contains_text, expect_value, expect_attribute, expect_count}`, `Page::expect_url`.
- **Network routing & event streams**: `Route` handle (`request`, `abort`, `continue_`, `fallback`, `fulfill`), `RouteFulfillOptions`, `RouteContinueOptions`, `Page::route_scoped`, `BrowserContext::route_scoped`, `ConsoleMessage` (`text`, `kind`), and race-free `@Stream.Stream::callback_scoped` streams `Page::{console_messages, page_errors, requests, responses, dialogs, downloads, popups}`.
- **Browser binary discovery & live E2E**: `find_chromium_executable()`, fixed `examples/page` wired into `playwright-build.sh` / `ci.sh`, and real Headless Chromium E2E tests in `Playwright/browser_e2e_test.mbt`.

### Changed
- **Dependency alignment**: Updated to `opraying/effect@0.4.4` and npm `effect@4.1.7`.

## v0.2.1 — 2026-11-28

### Changed
- Aligned `opraying/effect` dependency to `0.4.3` on `moonc v0.10.22`.

## v0.2.0 — 2026-11-27

### Added
- Initial Playwright handle surface (`BrowserType`, `Browser`, `BrowserContext`, `Page`, `Frame`, `FrameLocator`, `Locator`, `Keyboard`, `Mouse`, `Touchscreen`, `Clock`, `Tracing`, `Request`, `Response`, `Dialog`, `Download`, `FileChooser`), typed `Model` options/enums, and `Browser::layer` / `BrowserContext::layer`.


