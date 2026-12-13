# opraying/playwright — Consumer Guide

## Architecture

`opraying/playwright` wraps `playwright-core` in typed MoonBit handles and `opraying/effect` services (`js` target only). `Browser` and `BrowserContext` act as Effect environment services with scoped lifecycle layers, while transient objects (`Page`, `Frame`, `Locator`, `Keyboard`, `Mouse`, `Route`) are lightweight handle values returning `@Effect.Effect[_, @Errors.PlaywrightError, _]`.

## Packages

- `opraying/playwright/Playwright` — Engines (`chromium`, `firefox`, `webkit`), `Browser` / `BrowserContext` services (`browser`, `browser_context`, `Browser::layer`, `BrowserContext::layer`), handle methods, `expect_*` assertions, and `find_chromium_executable`
- `opraying/playwright/Model` — Option structs (`LaunchOptions::make`, `ContextOptions::make`, `GotoOptions::make`, `ClickOptions::make`, `FillOptions::make`, `Cookie::make`, `Viewport::make`, etc.) and wire enums (`WaitUntil`, `ColorScheme`, `LocatorState`, `MouseButton`)
- `opraying/playwright/Errors` — `PlaywrightError::{Timeout, Closed, Navigation, Failure}`

## Common Usage Patterns

```moonbit
// 1. Scoped browser layer + page interaction
let launch = @Model.LaunchOptions::make(
  headless=true,
  executable_path?=@Playwright.find_chromium_executable(),
)
let layer = @Playwright.Browser::layer(@Playwright.chromium(), options=launch)
let prog : @Effect.Effect[String, @Errors.PlaywrightError, @Effect.Provided[@Playwright.Browser]] = @Effect.gen(g => {
  let browser = @Playwright.browser().bind(g)
  let page = browser.new_page().bind(g)
  page.set_content("<h1>Hello</h1>").bind(g)
  page.get_by_role("heading").expect_text("Hello").bind(g)
  page.title().bind(g)
})
let _ = prog.provide_layer(layer)

// 2. Offline engine and option construction
let opts = @Model.ContextOptions::make(
  viewport=@Model.Viewport::make(1280, 720),
  color_scheme=@Model.ColorScheme::Dark,
)
```

## Consumer Invariants & Pitfalls

- **Use `Model` structs for options**: Always construct options via `@Model.*Options::make(...)`; encoders automatically omit `None` fields so Playwright defaults apply cleanly.
- **Keep `Page` and `Locator` as values**: Only `Browser` and `BrowserContext` are Effect services; do not wrap per-test `Page`, `Locator`, or `Route` handles in service layers.
- **Prefer `*_scoped` APIs inside `@Effect.HasScope`**: `new_context_scoped`, `new_page_scoped`, `launch_scoped`, and `route_scoped` tie browser/page/route cleanup to Effect scope finalizers.
- **Set a Chromium executable in headless environments**: Pass `executable_path?=@Playwright.find_chromium_executable()` or set `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH` when using system Chromium builds.
