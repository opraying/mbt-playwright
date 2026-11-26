# opraying/playwright

Effect-style [Playwright](https://playwright.dev/) for MoonBit. MoonBit compiles to JavaScript and calls `playwright-core`. `Effect`, `Layer`, and `Schema` come from `opraying/effect`.

Upstream reference: [`@effect-x/playwright`](https://github.com/effect-anything/pkgs/tree/main/packages/playwright) (the earlier Effect wrapper). This module does not mirror that wrapper one to one.

## Shape

| Piece | What it is |
| --- | --- |
| `Errors` | `PlaywrightError` suberror: `Timeout`, `Closed`, `Navigation`, `Failure` |
| `Model` | Option structs (`LaunchOptions`, `GotoOptions`, …) and enums. Playwright keys live in `scripts/options.mjs`. Not schemas |
| `Playwright` | Handles (`Browser`, `Page`, `Locator`, `Keyboard`, …) and their methods, one file per object |

`Browser` and `BrowserContext` are the only Effect services. A page, frame, locator, request, or input device is a value. `Browser::layer` launches a browser and closes it with the layer scope.

`Page`, `Frame`, and `Locator` cannot be separate MoonBit packages: methods live in the package that defines the type, and those types refer to each other.

## Quick start

```bash
./scripts/playwright-build.sh setup
./scripts/playwright-build.sh generate
./scripts/playwright-build.sh check
./scripts/playwright-build.sh example
```

`examples/app` prints `chromium`. It does not download a browser. Launching one needs `npx playwright-core install chromium` (or the `playwright` CLI) on the machine that runs the program.

```moonbit
let layer = @Playwright.Browser::layer(@Playwright.chromium(), options=launch)
let page = @Playwright.browser().flat_map(fn(browser) { browser.new_page_scoped() })
```

License: Apache-2.0.
