///|
/// - **Overlay**: raii-async — race-free Playwright page event streams backed by `@Stream.Stream::callback_scoped`.

///|
fn[A, R] page_event_stream(
  page : Page,
  event_name : String,
  decode : (@ffi.Js) -> A,
) -> @Stream.Stream[A, @Errors.PlaywrightError, R] {
  let target = @ffi.js(page)
  @Stream.Stream::callback_scoped(fn(
    queue : @Stream.CallbackQueue[A, @Errors.PlaywrightError],
  ) {
    @Effect.gen(g => {
      let token = @ffi.event_on(target, event_name, fn(raw) {
        ignore(queue.offer_unsafe(decode(raw)))
      })
      @Effect.add_finalizer(
        @Effect.sync(fn() { @ffi.event_off(target, event_name, token) }),
      ).bind_ok(g)
    })
  })
}

///|
/// Stream console messages emitted by the page.
///
/// - **Upstream**: `playwright-core` `Page` `"console"` event
pub fn[R] Page::console_messages(
  self : Page,
) -> @Stream.Stream[ConsoleMessage, @Errors.PlaywrightError, R] {
  page_event_stream(self, "console", fn(raw) { raw.cast() })
}

///|
/// Stream uncaught page errors mapped to `PlaywrightError`.
///
/// - **Upstream**: `playwright-core` `Page` `"pageerror"` event
pub fn[R] Page::page_errors(
  self : Page,
) -> @Stream.Stream[@Errors.PlaywrightError, @Errors.PlaywrightError, R] {
  page_event_stream(self, "pageerror", fn(raw) {
    @Errors.PlaywrightError::from_name(
      @ffi.error_name(raw),
      @ffi.error_message(raw),
    )
  })
}

///|
/// Stream network requests initiated by the page.
///
/// - **Upstream**: `playwright-core` `Page` `"request"` event
pub fn[R] Page::requests(
  self : Page,
) -> @Stream.Stream[Request, @Errors.PlaywrightError, R] {
  page_event_stream(self, "request", fn(raw) { raw.cast() })
}

///|
/// Stream network responses received by the page.
///
/// - **Upstream**: `playwright-core` `Page` `"response"` event
pub fn[R] Page::responses(
  self : Page,
) -> @Stream.Stream[Response, @Errors.PlaywrightError, R] {
  page_event_stream(self, "response", fn(raw) { raw.cast() })
}

///|
/// Stream JavaScript dialogs (`alert` / `confirm` / `prompt` / `beforeunload`) opened by the page.
///
/// - **Upstream**: `playwright-core` `Page` `"dialog"` event
pub fn[R] Page::dialogs(
  self : Page,
) -> @Stream.Stream[Dialog, @Errors.PlaywrightError, R] {
  page_event_stream(self, "dialog", fn(raw) { raw.cast() })
}

///|
/// Stream file downloads started by the page.
///
/// - **Upstream**: `playwright-core` `Page` `"download"` event
pub fn[R] Page::downloads(
  self : Page,
) -> @Stream.Stream[Download, @Errors.PlaywrightError, R] {
  page_event_stream(self, "download", fn(raw) { raw.cast() })
}

///|
/// Stream popup pages opened from this page.
///
/// - **Upstream**: `playwright-core` `Page` `"popup"` event
pub fn[R] Page::popups(
  self : Page,
) -> @Stream.Stream[Page, @Errors.PlaywrightError, R] {
  page_event_stream(self, "popup", fn(raw) { raw.cast() })
}
