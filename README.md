# opraying/playwright

Effect-style [Playwright](https://playwright.dev/) for MoonBit. MoonBit compiles to JavaScript and calls `playwright-core`. `Effect`, `Layer`, and `Schema` come from `opraying/effect`.

Upstream reference: [`@effect-x/playwright`](https://github.com/effect-anything/pkgs/tree/main/packages/playwright) (the earlier Effect wrapper). This module does not mirror that wrapper one to one.

## Shape

| Piece | What it is |
| --- | --- |
| `Errors` | `PlaywrightError` suberror: `Timeout`, `Closed`, `Navigation`, `Failure` |
| `Model` | Option structs (`LaunchOptions`, `ScreenshotOptions`, `Cookie`, `RouteFulfillOptions`, …) and enums (`WaitUntil`, `ScreenshotType`, `SameSite`, …) |
| `Playwright` | Handles (`Browser`, `Page`, `Locator`, `Route`, `ConsoleMessage`, …), methods, retrying `expect_*` assertions, scoped routing, and event streams |

`Browser` and `BrowserContext` are the only Effect services. A page, frame, locator, request, or input device is a value. `Browser::layer` launches a browser and closes it with the layer scope.

`Page`, `Frame`, and `Locator` cannot be separate MoonBit packages: methods live in the package that defines the type, and those types refer to each other.

## Quick start

```bash
./scripts/playwright-build.sh setup
./scripts/playwright-build.sh generate
./scripts/playwright-build.sh check
./scripts/playwright-build.sh example
```

`examples/app` prints `chromium`; `examples/page` and `Playwright/browser_e2e_test.mbt` launch a local Chromium binary via `@Playwright.find_chromium_executable()`. You can also set `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH` or install browsers with `npx playwright-core install chromium`. The E2E test runs on another engine with `PLAYWRIGHT_E2E_ENGINE=firefox|webkit` after `npx playwright-core install firefox webkit`.

```moonbit
let layer = @Playwright.Browser::layer(@Playwright.chromium(), options=launch)
let page = @Playwright.browser().flat_map(fn(browser) { browser.new_page_scoped() })
```

License: Apache-2.0.
