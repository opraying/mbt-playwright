///|
/// - **Overlay**: raii-async — one browser, and optionally one context, live in the
/// Effect environment and close with the layer scope. Pages, frames, and locators
/// stay values returned by methods.

///|
/// - **Upstream**: `playwright-core` `Browser`, provided as an Effect service.
pub impl @Effect.ServiceTag for Browser with fn service_id() {
  "@opraying/playwright/Browser"
}

///|
pub extend Browser with @Effect.ServiceTag::{service_id}

///|
pub(open) trait HasBrowser {
  fn browser_cap(Self) -> @Effect.Provided[Browser]
}

///|
pub impl HasBrowser for @Effect.Provided[Browser] with fn browser_cap(self) {
  self
}

///|
/// The browser in the environment.
///
/// - **Extension**: service accessor in `opraying/playwright/Playwright`.
pub fn[E, R : HasBrowser] browser() -> @Effect.Effect[Browser, E, R] {
  let _cap : (R) -> @Effect.Provided[Browser] = HasBrowser::browser_cap
  ignore(_cap)
  @Effect.service(HasBrowser::browser_cap)
}

///|
/// Launch `engine` into the environment and close it with the layer scope.
///
/// - **Extension**: scoped layer in `opraying/playwright/Playwright`.
pub fn[RIn] Browser::layer(
  engine : BrowserType,
  options? : @Model.LaunchOptions,
) -> @Effect.Layer[@Effect.Provided[Browser], @Errors.PlaywrightError, RIn] {
  let opened = match options {
    Some(value) => engine.launch(options=value)
    None => engine.launch()
  }
  @Effect.Layer::scoped_one(
    @Effect.acquire_release(opened, fn(browser) { browser.close().ignore() }),
  )
}

///|
/// - **Upstream**: `playwright-core` `BrowserContext`, provided as an Effect service.
pub impl @Effect.ServiceTag for BrowserContext with fn service_id() {
  "@opraying/playwright/BrowserContext"
}

///|
pub extend BrowserContext with @Effect.ServiceTag::{service_id}

///|
pub(open) trait HasBrowserContext {
  fn browser_context_cap(Self) -> @Effect.Provided[BrowserContext]
}

///|
pub impl HasBrowserContext for @Effect.Provided[BrowserContext] with fn browser_context_cap(
  self,
) {
  self
}

///|
/// The browser context in the environment.
///
/// - **Extension**: service accessor in `opraying/playwright/Playwright`.
pub fn[E, R : HasBrowserContext] browser_context() -> @Effect.Effect[
  BrowserContext,
  E,
  R,
] {
  let _cap : (R) -> @Effect.Provided[BrowserContext] = HasBrowserContext::browser_context_cap
  ignore(_cap)
  @Effect.service(HasBrowserContext::browser_context_cap)
}

///|
priv struct BrowserAndScope {
  browser : @Effect.Provided[Browser]
  scope : @Effect.Provided[@Effect.Scope]
}

///|
impl @Effect.HasScope for BrowserAndScope with fn scope_cap(self) {
  self.scope
}

///|
impl HasBrowser for BrowserAndScope with fn browser_cap(self) {
  self.browser
}

///|
/// Open one context on the environment browser and close it with the layer scope.
///
/// - **Extension**: scoped layer in `opraying/playwright/Playwright`.
pub fn[RIn : HasBrowser] BrowserContext::layer(
  options? : @Model.ContextOptions,
) -> @Effect.Layer[
  @Effect.Provided[BrowserContext],
  @Errors.PlaywrightError,
  RIn,
] {
  let opened : @Effect.Effect[
    BrowserContext,
    @Errors.PlaywrightError,
    _,
  ] = @Effect.gen(g => {
    let browser = browser().bind(g)
    match options {
      Some(value) => browser.new_context(options=value).bind(g)
      None => browser.new_context().bind(g)
    }
  })
  @Effect.Layer::scoped(
    @Effect.acquire_release(opened, fn(context) { context.close().ignore() }),
    fn(env, scope) {
      BrowserAndScope::{ browser: HasBrowser::browser_cap(env), scope, }
    },
  )
}
