///|
/// - **Overlay**: higher-order — retrying Playwright locator and page assertions.

///|
fn is_selector_syntax_error(name : String, message : String) -> Bool {
  name == "SyntaxError" ||
  message.contains("is not a valid selector") ||
  message.contains("Unexpected token") ||
  message.contains("Unknown engine") ||
  message.contains("Failed to parse selector") ||
  message.contains("Error while parsing selector")
}

///|
fn[R] retry_until(
  label : String,
  timeout_ms : Int32,
  poll_ms : Int32,
  probe : (Int32) -> @Effect.Effect[
    Result[Unit, String],
    @Errors.PlaywrightError,
    R,
  ],
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  let step_ms = if poll_ms > 0 { poll_ms } else { 50 }
  let budget_ms = if timeout_ms >= 0 { timeout_ms } else { 0 }
  @Effect.gen(g => {
    let start_ms = @ffi.now_ms()
    let mut last_msg = "condition did not hold"
    while true {
      let attempt = probe(step_ms).catch_(fn(err) {
        match err {
          @Errors.PlaywrightError::Timeout(message~) =>
            @Effect.succeed(Err(message))
          @Errors.PlaywrightError::Failure(name~, message~) =>
            if is_selector_syntax_error(name, message) {
              @Effect.fail(err)
            } else {
              @Effect.succeed(Err(message))
            }
          other => @Effect.fail(other)
        }
      })
      match attempt.bind(g) {
        Ok(_) => return ()
        Err(msg) => last_msg = msg
      }
      let elapsed_ms = @ffi.now_ms() - start_ms
      if elapsed_ms >= budget_ms.to_double() {
        @Effect.fail(
          @Errors.PlaywrightError::Timeout(
            message="expect failed [\{label}] after \{elapsed_ms.to_int()}ms: \{last_msg}",
          ),
        ).bind(g)
      }
      @Effect.sleep(@Effect.Duration::millis(step_ms)).bind_ok(g)
    }
  })
}

///|
fn opt_str_repr(v : String?) -> String {
  match v {
    Some(s) => "\"" + s + "\""
    None => "None"
  }
}

///|
/// Poll until the locator resolves to a visible element.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_visible(
  self : Locator,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_visible", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      if self.count().bind(g) == 0 {
        Err("locator matched 0 elements")
      } else {
        let visible = self
          .first()
          .is_visible(options=@Model.TimeoutOptions::make(timeout=step_ms))
          .bind(g)
        if visible {
          Ok(())
        } else {
          Err("element is not visible")
        }
      }
    })
  })
}

///|
/// Poll until the locator is absent or hidden.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_hidden(
  self : Locator,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_hidden", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      if self.count().bind(g) == 0 {
        Ok(())
      } else {
        let visible = self
          .first()
          .is_visible(options=@Model.TimeoutOptions::make(timeout=step_ms))
          .bind(g)
        if !visible {
          Ok(())
        } else {
          Err("element is still visible")
        }
      }
    })
  })
}

///|
/// Poll until the locator's `inner_text` equals `expected`.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_text(
  self : Locator,
  expected : String,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_text", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      if self.count().bind(g) == 0 {
        Err("expected text \"\{expected}\" but locator matched 0 elements")
      } else {
        let actual = self
          .first()
          .inner_text(options=@Model.TimeoutOptions::make(timeout=step_ms))
          .bind(g)
        if actual == expected {
          Ok(())
        } else {
          Err("expected \"\{expected}\", got \"\{actual}\"")
        }
      }
    })
  })
}

///|
/// Poll until the locator's `inner_text` contains `substring`.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_contains_text(
  self : Locator,
  substring : String,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_contains_text", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      if self.count().bind(g) == 0 {
        Err(
          "expected substring \"\{substring}\" but locator matched 0 elements",
        )
      } else {
        let actual = self
          .first()
          .inner_text(options=@Model.TimeoutOptions::make(timeout=step_ms))
          .bind(g)
        if actual.contains(substring) {
          Ok(())
        } else {
          Err("expected text containing \"\{substring}\", got \"\{actual}\"")
        }
      }
    })
  })
}

///|
/// Poll until the form control's `input_value` equals `expected`.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_value(
  self : Locator,
  expected : String,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_value", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      if self.count().bind(g) == 0 {
        Err("expected value \"\{expected}\" but locator matched 0 elements")
      } else {
        let actual = self
          .first()
          .input_value(options=@Model.TimeoutOptions::make(timeout=step_ms))
          .bind(g)
        if actual == expected {
          Ok(())
        } else {
          Err("expected value \"\{expected}\", got \"\{actual}\"")
        }
      }
    })
  })
}

///|
/// Poll until attribute `name` equals `expected`.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_attribute(
  self : Locator,
  name : String,
  expected : String?,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_attribute(\{name})", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      if self.count().bind(g) == 0 {
        Err("expected attribute \{name} but locator matched 0 elements")
      } else {
        let actual = self
          .first()
          .get_attribute(
            name,
            options=@Model.TimeoutOptions::make(timeout=step_ms),
          )
          .bind(g)
        if actual == expected {
          Ok(())
        } else {
          Err(
            "expected attribute \{name}=\{opt_str_repr(expected)}, got \{opt_str_repr(actual)}",
          )
        }
      }
    })
  })
}

///|
/// Poll until the locator count equals `expected`.
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_count(
  self : Locator,
  expected : Int32,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_count", timeout_ms, poll_ms, fn(_step_ms) {
    @Effect.gen(g => {
      let n = self.count().bind(g)
      if n == expected {
        Ok(())
      } else {
        Err("expected count \{expected}, got \{n}")
      }
    })
  })
}

///|
/// Poll until `page.url()` equals `expected` (or contains it when `exact=false`).
///
/// - **Extension**: retrying assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Page::expect_url(
  self : Page,
  expected : String,
  exact~ : Bool = true,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_url", timeout_ms, poll_ms, fn(_step_ms) {
    let actual = self.url()
    let matched = if exact {
      actual == expected
    } else {
      actual.contains(expected)
    }
    if matched {
      @Effect.succeed(Ok(()))
    } else {
      @Effect.succeed(Err("expected url \"\{expected}\", got \"\{actual}\""))
    }
  })
}
