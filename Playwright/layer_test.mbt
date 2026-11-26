///|
struct ScopedHost {
  browser : @Effect.Provided[@Playwright.Browser]
  context : @Effect.Provided[@Playwright.BrowserContext]
}

///|
test "browser layer output is the browser service" {
  let layer : @Effect.Layer[
    @Effect.Provided[@Playwright.Browser],
    @Errors.PlaywrightError,
    Unit,
  ] = @Playwright.Browser::layer(@Playwright.chromium())
  let program : @Effect.Effect[
    @Playwright.Browser,
    @Errors.PlaywrightError,
    @Effect.Provided[@Playwright.Browser],
  ] = @Playwright.browser()
  let provided : @Effect.Effect[
    @Playwright.Browser,
    @Errors.PlaywrightError,
    Unit,
  ] = program.provide_layer(layer)
  ignore(provided)
}

///|
test "context layer needs the browser service" {
  let browser_layer : @Effect.Layer[
    @Effect.Provided[@Playwright.Browser],
    @Errors.PlaywrightError,
    Unit,
  ] = @Playwright.Browser::layer(@Playwright.firefox())
  let context_layer : @Effect.Layer[
    @Effect.Provided[@Playwright.BrowserContext],
    @Errors.PlaywrightError,
    @Effect.Provided[@Playwright.Browser],
  ] = @Playwright.BrowserContext::layer()
  let merged = context_layer.provide_merge(browser_layer, fn(context, browser) {
    let host = ScopedHost::{ browser, context, }
    ignore(host.browser)
    ignore(host.context)
    host
  })
  ignore(merged)
}
