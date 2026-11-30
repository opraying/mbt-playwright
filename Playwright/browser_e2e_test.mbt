///|
/// Engine under test: `PLAYWRIGHT_E2E_ENGINE=chromium|firefox|webkit` (default `chromium`).
extern "js" fn e2e_engine_name() -> String =
  #| () => (typeof process !== "undefined" && process.env.PLAYWRIGHT_E2E_ENGINE) || "chromium"

///|
/// Chromium is located with `find_chromium_executable`; Firefox and WebKit use the
/// build `playwright-core` installed (`PLAYWRIGHT_BROWSERS_PATH` or its default cache).
fn[RIn] e2e_browser_layer() -> @Effect.Layer[
  @Effect.Provided[@Playwright.Browser],
  @Errors.PlaywrightError,
  RIn,
] {
  match e2e_engine_name() {
    "chromium" => {
      let exec_path = match @Playwright.find_chromium_executable() {
        Some(p) => p
        None => abort("Chromium executable not found for Playwright E2E test")
      }
      @Playwright.Browser::layer(
        @Playwright.chromium(),
        options=@Model.LaunchOptions::make(
          headless=true,
          executable_path=exec_path,
          timeout=20000,
        ),
      )
    }
    "firefox" =>
      @Playwright.Browser::layer(
        @Playwright.firefox(),
        options=@Model.LaunchOptions::make(headless=true, timeout=20000),
      )
    "webkit" =>
      @Playwright.Browser::layer(
        @Playwright.webkit(),
        options=@Model.LaunchOptions::make(headless=true, timeout=20000),
      )
    other => abort("unknown PLAYWRIGHT_E2E_ENGINE: " + other)
  }
}

///|
async test "Headless browser: screenshot, cookies, wait_for_function/expect, route_scoped, and console_messages stream" {
  let browser_layer = e2e_browser_layer()
  let body_html =
    #|<!doctype html><html><body>
    #|  <h1 id="title">Booting</h1>
    #|  <ul id="items"><li>one</li><li>two</li></ul>
    #|  <button id="go">Load</button>
    #|  <div id="api-out"></div>
    #|  <script>
    #|    setTimeout(() => {
    #|      document.getElementById('title').textContent = 'Ready';
    #|      globalThis.__pwReady = true;
    #|      console.log('boot-ready');
    #|    }, 40);
    #|    document.getElementById('go').addEventListener('click', async () => {
    #|      const res = await fetch('http://playwright.local/api/hello');
    #|      const data = await res.json();
    #|      document.getElementById('api-out').textContent = data.greeting;
    #|    });
    #|  </script>
    #|</body></html>
  let prog : @Effect.Effect[
    (
      Int32,
      Int32,
      Int32,
      String,
      Int32,
      Int32,
      Array[String],
      String,
      Bytes,
      Bytes,
      Bytes,
      Array[String],
    ),
    @Errors.PlaywrightError,
    @Effect.Provided[@Playwright.Browser],
  ] = @Effect.gen(g => {
    let browser = @Playwright.browser().bind(g)
    let ctx = browser.new_context().bind(g)
    let page = ctx.new_page().bind(g)

    // 1. Browser::contexts + BrowserContext::pages
    let ctx_count = browser.contexts().length()
    let page_count = ctx.pages().length()

    // 2. Cookies + storageState + clear_cookies
    ctx
    .add_cookies([
      @Model.Cookie::make(
        "session_id",
        "abc-123",
        url="http://playwright.local/",
        http_only=true,
        same_site=@Model.SameSite::Lax,
      ),
    ])
    .bind(g)
    let cookie_count = ctx
      .cookies(urls=["http://playwright.local/"])
      .bind(g)
      .length()
    let state_json = ctx.storage_state_json().bind(g)
    ctx.clear_cookies().bind(g)
    let after_clear_count = ctx.cookies().bind(g).length()

    // 3. route_scoped + Response::{status, text, body} + console_messages stream
    let inner_prog : @Effect.Effect[
      (Int32, Array[String], String, Bytes, Bytes, Bytes, Array[String]),
      @Errors.PlaywrightError,
      @Effect.ScopeOnly,
    ] = @Effect.gen(rg => {
      page
      .route_scoped("http://playwright.local/**", fn(route) {
        let url = route.request().url()
        if url.has_suffix("/api/hello") {
          route.fulfill(
            options=@Model.RouteFulfillOptions::make(
              status=200,
              content_type="application/json",
              headers={ "x-mock": "yes" },
              body="{\"greeting\":\"hello from route\"}",
            ),
          )
        } else {
          route.fulfill(
            options=@Model.RouteFulfillOptions::make(
              status=200,
              content_type="text/html",
              body=body_html,
            ),
          )
        }
      })
      .bind(rg)

      // Attach console_messages stream BEFORE goto so there is zero listener race
      let console_fiber : @Effect.Fiber[Array[String], @Errors.PlaywrightError] = page
        .console_messages()
        .map(fn(m) { m.kind() + ":" + m.text() })
        .take(1)
        .run_collect()
        .fork_detach(start_immediately=true)
        .bind_ok(rg)
      @Effect.yield_now().bind_ok(rg)

      let resp_status = match page.goto("http://playwright.local/").bind(rg) {
        Some(r) => r.status()
        None => abort("expected navigation response")
      }

      // wait_for_function + retrying expect_* + all_inner_texts
      page
      .wait_for_function(
        "globalThis.__pwReady === true",
        options=@Model.WaitForFunctionOptions::make(timeout=5000),
      )
      .bind(rg)
      page.locator("#title").expect_visible().bind(rg)
      page.locator("#title").expect_text("Ready").bind(rg)
      page.locator("#items li").expect_count(2).bind(rg)
      let items = page.locator("#items li").all_inner_texts().bind(rg)
      // A multi-match locator fails on the first attempt (default 5s budget
      // left untouched), as `Failure`, not as a `Timeout` after the retry window.
      let mut strict_msg = ""
      let mut strict_is_failure = false
      let strict_t0 = @ffi.now_ms()
      let _ = page
        .locator("#items li")
        .expect_text("one")
        .catch_(fn(e) {
          strict_msg = e.message()
          strict_is_failure = e is @Errors.PlaywrightError::Failure(..)
          @Effect.succeed(())
        })
        .bind(rg)
      let strict_dt = @ffi.now_ms() - strict_t0
      if !strict_msg.contains("strict mode violation") || !strict_is_failure {
        abort(
          "expected strict mode violation Failure on multi-match locator, got: " +
          strict_msg,
        )
      }
      if strict_dt >= 2000.0 {
        abort(
          "strict mode violation must fail fast, took \{strict_dt.to_int()}ms",
        )
      }
      let mut hidden_msg = ""
      let _ = page
        .locator("#items li")
        .expect_hidden()
        .catch_(fn(e) {
          hidden_msg = e.message()
          @Effect.succeed(())
        })
        .bind(rg)
      if !hidden_msg.contains("strict mode violation") {
        abort("expect_hidden must reject a multi-match locator: " + hidden_msg)
      }
      page.locator("#items li").first().expect_text("one").bind(rg)

      // Attach wait_for_response BEFORE click so there is zero response listener race
      let resp_fiber : @Effect.Fiber[
        @Playwright.Response,
        @Errors.PlaywrightError,
      ] = page
        .wait_for_response("**/api/hello")
        .fork_detach(start_immediately=true)
        .bind_ok(rg)
      @Effect.yield_now().bind_ok(rg)
      page.locator("#go").click().bind(rg)
      let api_resp = resp_fiber.join().bind(rg)
      let api_text = api_resp.text().bind(rg)
      let api_bytes = api_resp.body().bind(rg)
      page.locator("#api-out").expect_text("hello from route").bind(rg)

      // Page::screenshot & Locator::screenshot PNG magic header
      let png = page
        .screenshot(
          options=@Model.ScreenshotOptions::make(
            kind=@Model.ScreenshotType::Png,
          ),
        )
        .bind(rg)
      let el_png = page.locator("#title").screenshot().bind(rg)

      let console_logs = console_fiber.join().bind(rg)
      (resp_status, items, api_text, api_bytes, png, el_png, console_logs)
    })
    let r = @Effect.scoped(inner_prog).bind(g)

    page.close().bind(g)
    ctx.close().bind(g)
    (
      ctx_count,
      page_count,
      cookie_count,
      state_json,
      after_clear_count,
      r.0,
      r.1,
      r.2,
      r.3,
      r.4,
      r.5,
      r.6,
    )
  })
  let res = @Async.wait(prog.provide_layer(browser_layer))
  assert_eq(res.0, 1)
  assert_eq(res.1, 1)
  assert_eq(res.2, 1)
  assert_true(res.3.contains("session_id"))
  assert_eq(res.4, 0)
  assert_eq(res.5, 200)
  assert_eq(res.6, ["one", "two"])
  assert_eq(res.7, "{\"greeting\":\"hello from route\"}")
  assert_true(res.8.length() > 0)
  assert_true(res.9.length() > 8)
  assert_eq(res.9[0], b'\x89')
  assert_eq(res.9[1], b'P')
  assert_eq(res.9[2], b'N')
  assert_eq(res.9[3], b'G')
  assert_true(res.10.length() > 8)
  assert_eq(res.11, ["log:boot-ready"])
}

///|
async test "Playwright safety: failing route_scoped invokes on_error without crashing, invalid selector fails fast, headless=false discovery skips headless-shell" {
  match @Playwright.find_chromium_executable(headless=false) {
    Some(p) => assert_false(p.has_suffix("chrome-headless-shell"))
    None => ()
  }
  let browser_layer = e2e_browser_layer()
  let route_errors : Array[String] = []
  let html = "<!doctype html><html><body><h1 id=\"ok\">Hi</h1><script>window.__errStatus = 'none'; window.__runFetch = () => fetch('http://pw-fail.local/boom').then(() => { window.__errStatus = 'ok'; }).catch(() => { window.__errStatus = 'aborted'; });</script></body></html>"
  let prog : @Effect.Effect[
    (String, Bool, Double),
    @Errors.PlaywrightError,
    @Effect.Provided[@Playwright.Browser],
  ] = @Effect.gen(g => {
    let browser = @Playwright.browser().bind(g)
    let ctx = browser.new_context().bind(g)
    let page = ctx.new_page().bind(g)
    let inner : @Effect.Effect[
      (String, Bool, Double),
      @Errors.PlaywrightError,
      @Effect.ScopeOnly,
    ] = @Effect.gen(rg => {
      page
      .route_scoped(
        "http://pw-fail.local/**",
        fn(route) {
          if route.request().url().has_suffix("/boom") {
            @Effect.fail(
              @Errors.PlaywrightError::Failure(
                name="RouteMockError",
                message="intentional route fail",
              ),
            )
          } else {
            route.fulfill(
              options=@Model.RouteFulfillOptions::make(
                status=200,
                content_type="text/html",
                body=html,
              ),
            )
          }
        },
        on_error=fn(err) { route_errors.push(err.message()) },
      )
      .bind(rg)
      let _ = page.goto("http://pw-fail.local/").bind(rg)
      let _ = page.evaluate_json("window.__runFetch()").bind(rg)
      let err_status = page.evaluate_json("window.__errStatus").bind(rg)
      let t0 = @ffi.now_ms()
      let mut selector_failed_fast = false
      let _ = page
        .locator("[invalid=")
        .expect_visible(timeout_ms=5000, poll_ms=50)
        .catch_(fn(_e) {
          selector_failed_fast = true
          @Effect.succeed(())
        })
        .bind(rg)
      let dt = @ffi.now_ms() - t0
      (err_status, selector_failed_fast, dt)
    })
    let out = @Effect.scoped(inner).bind(g)
    ctx.close().bind(g)
    out
  })
  let (err_status, failed_fast, dt) = @Async.wait(
    prog.provide_layer(browser_layer),
  )
  assert_eq(err_status, "\"aborted\"")
  assert_eq(route_errors, ["intentional route fail"])
  assert_eq(failed_fast, true)
  assert_true(dt < 2000.0)
}
