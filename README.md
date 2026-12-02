# opraying/playwright

Playwright for MoonBit. MoonBit compiles to JavaScript and calls `playwright-core`. `Effect`, `Layer`, and `Schema` come from `opraying/effect`.

A program has one browser and many pages. `Browser` and `BrowserContext` are services. `Page`, `Frame`, `Locator`, and the input devices are values.

## Scripts

`./scripts/playwright-build.sh` is the entry point: `generate`, `check`, and `test`. `./scripts/ci.sh` is the full gate. `./scripts/new-app.sh` scaffolds an example. Commands and invariants are in `AGENTS.md`.

## Design

The shape follows Playwright's handle model. Options are MoonBit structs in `Model`, and their encoders omit `None`. The method list lives in `scripts/surface.mjs`; generated bindings are not edited by hand. The runtime pin lives in the repository `package.json`.

## Example

`examples/app` does not launch a browser. It names the three engines and builds the launch options:

```moonbit
fn main {
  let engines = [
    @Playwright.chromium(),
    @Playwright.firefox(),
    @Playwright.webkit(),
  ]
  let names = engines.map(fn(engine) { engine.name() }).join(",")
  let launch = @Model.LaunchOptions::make(headless=true, timeout=15000)
  println("engines=\{names}")
  ignore(launch)
}
```

`examples/page` launches Chromium, opens a page, and uses a locator. `examples/fail` is the error path. Set `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH`, or install browsers with `playwright-core`, before the end-to-end example.

## Handles and services

Do not turn `Page` or `Locator` into a service: a test creates many of them. Pass `Model` structs instead of raw Playwright option objects. Keep the handle types in one MoonBit package, because the types refer to each other.

## License

Apache-2.0. Copyright the opraying contributors.

Playwright is Apache-2.0, copyright Microsoft.
