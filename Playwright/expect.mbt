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
/// Playwright reports a locator that resolves to several elements as
/// `Error: strict mode violation: ...` and does not retry it.
fn is_strict_mode_violation(message : String) -> Bool {
  message.contains("strict mode violation")
}

///|
fn[R] strict_mode_violation(
  n : Int32,
) -> @Effect.Effect[Result[Unit, String], @Errors.PlaywrightError, R] {
  @Effect.fail(
    @Errors.PlaywrightError::Failure(
      name="Error",
      message="strict mode violation: locator resolved to \{n} elements",
    ),
  )
}

///|
/// Retry `probe` until it returns `Ok` or `timeout_ms` of wall-clock time passed.
/// Selector syntax errors and strict mode violations are not retried: they fail
/// on the first attempt, as upstream Playwright does.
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
            } else if is_strict_mode_violation(message) {
              @Effect.fail(
                @Errors.PlaywrightError::Failure(
                  name~,
                  message="expect failed [\{label}]: \{message}",
                ),
              )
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
fn[R] probe_single(
  loc : Locator,
  missing_msg : String,
  check : (Locator) -> @Effect.Effect[
    Result[Unit, String],
    @Errors.PlaywrightError,
    R,
  ],
) -> @Effect.Effect[Result[Unit, String], @Errors.PlaywrightError, R] {
  @Effect.gen(g => {
    let n = loc.count().bind(g)
    if n == 0 {
      Err(missing_msg)
    } else if n > 1 {
      strict_mode_violation(n).bind(g)
    } else {
      check(loc).bind(g)
    }
  })
}

///|
/// Poll until the locator resolves strictly to one visible element.
///
/// - **Extension**: retrying strict assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_visible(
  self : Locator,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_visible", timeout_ms, poll_ms, fn(step_ms) {
    probe_single(self, "locator matched 0 elements", fn(loc) {
      @Effect.gen(g => {
        let visible = loc
          .is_visible(options=@Model.TimeoutOptions::make(timeout=step_ms))
          .bind(g)
        if visible {
          Ok(())
        } else {
          Err("element is not visible")
        }
      })
    })
  })
}

///|
/// Poll until the locator is absent or strictly resolves to one hidden element.
///
/// - **Extension**: retrying strict assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_hidden(
  self : Locator,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_hidden", timeout_ms, poll_ms, fn(step_ms) {
    @Effect.gen(g => {
      let n = self.count().bind(g)
      if n == 0 {
        Ok(())
      } else if n > 1 {
        strict_mode_violation(n).bind(g)
      } else {
        let visible = self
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
/// Poll until the locator strictly resolves to one element whose `inner_text` equals `expected`.
///
/// - **Extension**: retrying strict assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_text(
  self : Locator,
  expected : String,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_text", timeout_ms, poll_ms, fn(step_ms) {
    probe_single(
      self,
      "expected text \"\{expected}\" but locator matched 0 elements",
      fn(loc) {
        @Effect.gen(g => {
          let actual = loc
            .inner_text(options=@Model.TimeoutOptions::make(timeout=step_ms))
            .bind(g)
          if actual == expected {
            Ok(())
          } else {
            Err("expected \"\{expected}\", got \"\{actual}\"")
          }
        })
      },
    )
  })
}

///|
/// Poll until the locator strictly resolves to one element whose `inner_text` contains `substring`.
///
/// - **Extension**: retrying strict assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_contains_text(
  self : Locator,
  substring : String,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_contains_text", timeout_ms, poll_ms, fn(step_ms) {
    probe_single(
      self,
      "expected substring \"\{substring}\" but locator matched 0 elements",
      fn(loc) {
        @Effect.gen(g => {
          let actual = loc
            .inner_text(options=@Model.TimeoutOptions::make(timeout=step_ms))
            .bind(g)
          if actual.contains(substring) {
            Ok(())
          } else {
            Err("expected text containing \"\{substring}\", got \"\{actual}\"")
          }
        })
      },
    )
  })
}

///|
/// Poll until the locator strictly resolves to one form control whose `input_value` equals `expected`.
///
/// - **Extension**: retrying strict assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_value(
  self : Locator,
  expected : String,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_value", timeout_ms, poll_ms, fn(step_ms) {
    probe_single(
      self,
      "expected value \"\{expected}\" but locator matched 0 elements",
      fn(loc) {
        @Effect.gen(g => {
          let actual = loc
            .input_value(options=@Model.TimeoutOptions::make(timeout=step_ms))
            .bind(g)
          if actual == expected {
            Ok(())
          } else {
            Err("expected value \"\{expected}\", got \"\{actual}\"")
          }
        })
      },
    )
  })
}

///|
/// Poll until the locator strictly resolves to one element whose attribute `name` equals `expected`.
///
/// - **Extension**: retrying strict assertion helper in `opraying/playwright/Playwright`.
pub fn[R] Locator::expect_attribute(
  self : Locator,
  name : String,
  expected : String?,
  timeout_ms~ : Int32 = 5000,
  poll_ms~ : Int32 = 50,
) -> @Effect.Effect[Unit, @Errors.PlaywrightError, R] {
  retry_until("expect_attribute(\{name})", timeout_ms, poll_ms, fn(step_ms) {
    probe_single(
      self,
      "expected attribute \{name} but locator matched 0 elements",
      fn(loc) {
        @Effect.gen(g => {
          let actual = loc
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
        })
      },
    )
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
