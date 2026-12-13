# opraying/playwright

Effect-style Playwright bindings for MoonBit (`js` target), built on `opraying/effect` and npm `playwright-core`. `Browser` and `BrowserContext` are Effect services; `Page`, `Frame`, `Locator`, `Keyboard`, `Mouse`, and `Route` are handle values.

- **Supported targets**: `js`
- **Dependencies**: `opraying/effect` (plus npm `playwright-core` and `effect`)

## Packages

| Package | Role |
| --- | --- |
| `opraying/playwright/Playwright` | Browser engines (`chromium`, `firefox`, `webkit`), `Browser` and `BrowserContext` services/layers, handle types (`Page`, `Frame`, `FrameLocator`, `Locator`, `Keyboard`, `Mouse`, `Touchscreen`, `Route`, `Request`, `Response`, `Clock`, `Tracing`), locator expectations (`Locator::expect_*`, `Page::expect_url`), and `find_chromium_executable` |
| `opraying/playwright/Model` | Typed option structs (`LaunchOptions`, `ContextOptions`, `GotoOptions`, `ClickOptions`, `FillOptions`, `PdfOptions`, `Cookie`, `Viewport`, etc.) and wire enums (`WaitUntil`, `ColorScheme`, `LocatorState`, `MouseButton`, etc.) |
| `opraying/playwright/Errors` | Typed `PlaywrightError` (`Timeout`, `Closed`, `Navigation`, `Failure`) |

## Usage

Add `opraying/playwright` to your `moon.mod` and install the JS runtime dependencies (`playwright-core` and `effect`):

```json
{
  "opraying/playwright": "0.4.2"
}
```

```sh
npm install playwright-core effect
```

Launch Chromium through `Browser::layer`, open a page inside `Effect.gen`, and query elements with locators:

```moonbit
async fn main {
  let launch = @Model.LaunchOptions::make(
    headless=true,
    executable_path?=@Playwright.find_chromium_executable(),
    timeout=20000,
  )
  let layer = @Playwright.Browser::layer(@Playwright.chromium(), options=launch)
  let html =
    #|<main>
    #|  <h1>Example</h1>
    #|  <button>Go</button>
    #|  <p>body</p>
    #|</main>
  let program : @Effect.Effect[
    Unit,
    @Errors.PlaywrightError,
    @Effect.Provided[@Playwright.Browser],
  ] = @Effect.gen(g => {
    let browser = @Playwright.browser().bind(g)
    let page = browser.new_page().bind(g)
    page.set_content(html).bind(g)
    let heading = page.get_by_role("heading").inner_text().bind(g)
    let paragraphs = page.locator("p").count().bind(g)
    println("h1=\{heading} paragraphs=\{paragraphs}")
  })
  try program.provide_layer(layer) |> @Async.wait catch {
    err => abort("playwright failed: \{err}")
  }
}
```

### Runtime Notes

- **Browser binaries**: Ensure Playwright browsers are installed (`npx playwright-core install chromium`) or set `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH` (resolved automatically by `find_chromium_executable()`).
- **Target restriction**: This module compiles only for `--target js`.

## Changelog & License

See [CHANGELOG.md](CHANGELOG.md) for release history and [LICENSE](LICENSE) (Apache-2.0). Copyright the opraying contributors. Playwright is Apache-2.0, copyright Microsoft.
