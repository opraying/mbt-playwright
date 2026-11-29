///|
/// - **Overlay**: raii-async — scoped network interception (`Page::route_scoped`, `BrowserContext::route_scoped`) and `Route` disposition methods.

///|
/// Abort the routed request.
///
/// - **Upstream**: `playwright-core` `Route.abort`
pub fn[R] Route::abort(
  self : Route,
  error_code? : String,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  let code_js = match error_code {
    Some(c) => @ffi.js(c)
    None => @ffi.ffi_undefined()
  }
  let raw : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
    @ffi.route_abort(@ffi.js(self), code_js)
  })
  raw.as_unit()
}

///|
/// Continue the routed request with optional overrides.
///
/// - **Upstream**: `playwright-core` `Route.continue`
pub fn[R] Route::continue_(
  self : Route,
  options? : @Model.RouteContinueOptions,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  let opts_js = match options {
    Some(o) => encode_route_continue_options(o)
    None => @ffi.ffi_undefined()
  }
  let raw : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
    @ffi.route_continue(@ffi.js(self), opts_js)
  })
  raw.as_unit()
}

///|
/// Fall back to the next matching route handler.
///
/// - **Upstream**: `playwright-core` `Route.fallback`
pub fn[R] Route::fallback(
  self : Route,
  options? : @Model.RouteContinueOptions,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  let opts_js = match options {
    Some(o) => encode_route_continue_options(o)
    None => @ffi.ffi_undefined()
  }
  let raw : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
    @ffi.route_fallback(@ffi.js(self), opts_js)
  })
  raw.as_unit()
}

///|
/// Fulfill the routed request with a synthetic HTTP response.
///
/// - **Upstream**: `playwright-core` `Route.fulfill`
pub fn[R] Route::fulfill(
  self : Route,
  options? : @Model.RouteFulfillOptions,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  let opts_js = match options {
    Some(o) => encode_route_fulfill_options(o)
    None => @ffi.ffi_undefined()
  }
  let raw : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
    @ffi.route_fulfill(@ffi.js(self), opts_js)
  })
  raw.as_unit()
}

///|
fn[R : @Effect.HasScope] register_scoped_route(
  target : @ffi.Js,
  pattern : String,
  handler : (Route) -> @Effect.Effect[
    Unit,
    @Errors.PlaywrightError,
    @Effect.NoEnv,
  ],
  on_error : ((@Errors.PlaywrightError) -> Unit)?,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  let report_err = fn(err : @Errors.PlaywrightError) {
    match on_error {
      Some(cb) => cb(err)
      None => @ffi.warn_route_error(err.to_string())
    }
  }
  let opened : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
    @ffi.route_add(target, pattern, fn(route_js) {
      let route : Route = route_js.cast()
      let safe_eff : @Effect.Effect[Unit, @Effect.NoError, @Effect.NoEnv] = handler(
        route,
      ).catch_(fn(err) {
        report_err(err)
        route.abort().ignore()
      })
      @ffi.route_safe_promise(
        route_js,
        fn() { @ffi.js(@Effect.run_promise(safe_eff)) },
        fn(err_js) {
          report_err(
            @Errors.PlaywrightError::from_name(
              @ffi.error_name(err_js),
              @ffi.error_message(err_js),
            ),
          )
        },
      )
    })
  })
  @Effect.acquire_release(opened, fn(token) {
    let unroute : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
      @ffi.route_remove(target, pattern, token)
    })
    unroute.ignore()
  }).as_unit()
}

///|
/// Register a route handler for URLs matching `pattern` on `self`, automatically
/// unrouting the handler when the enclosing `Scope` closes.
///
/// - **Upstream**: `playwright-core` `Page.route`
pub fn[R : @Effect.HasScope] Page::route_scoped(
  self : Page,
  pattern : String,
  handler : (Route) -> @Effect.Effect[
    Unit,
    @Errors.PlaywrightError,
    @Effect.NoEnv,
  ],
  on_error? : (@Errors.PlaywrightError) -> Unit,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  register_scoped_route(@ffi.js(self), pattern, handler, on_error)
}

///|
/// Register a route handler for URLs matching `pattern` across all pages in `self`,
/// automatically unrouting the handler when the enclosing `Scope` closes.
///
/// - **Upstream**: `playwright-core` `BrowserContext.route`
pub fn[R : @Effect.HasScope] BrowserContext::route_scoped(
  self : BrowserContext,
  pattern : String,
  handler : (Route) -> @Effect.Effect[
    Unit,
    @Errors.PlaywrightError,
    @Effect.NoEnv,
  ],
  on_error? : (@Errors.PlaywrightError) -> Unit,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  register_scoped_route(@ffi.js(self), pattern, handler, on_error)
}
