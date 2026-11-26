///|
/// - **Extension**: domain error for `playwright-core`, split by the failure the caller can handle.
///
/// `@effect-x/playwright` keeps one `PlaywrightError` with `reason: "Timeout" | "Unknown"`
/// and an untyped cause. Callers here match a variant.

///|
pub(all) suberror PlaywrightError {
  /// The operation hit its Playwright timeout.
  Timeout(message~ : String)
  /// The browser, context, or page was closed.
  Closed(message~ : String)
  /// A navigation failed. `url` is set when the failure names one.
  Navigation(message~ : String, url~ : String?)
  /// Any other Playwright failure. `name` is the JavaScript error name.
  Failure(name~ : String, message~ : String)
}

///|
/// - **Extension**: MoonBit suberror accessor in `opraying/playwright/Errors`.
pub fn PlaywrightError::message(self : PlaywrightError) -> String {
  match self {
    Timeout(message~) => message
    Closed(message~) => message
    Navigation(message~, ..) => message
    Failure(message~, ..) => message
  }
}

///|
/// Classify a `playwright-core` error name. `TimeoutError` and `TargetClosedError`
/// are the names Playwright assigns; navigation failures stay in the message.
///
/// - **Extension**: MoonBit suberror decoder in `opraying/playwright/Errors`.
pub fn PlaywrightError::from_name(
  name : String,
  message : String,
) -> PlaywrightError {
  match name {
    "TimeoutError" => Timeout(message~)
    "TargetClosedError" => Closed(message~)
    _ =>
      if is_navigation(name, message) {
        Navigation(message~, url=None)
      } else {
        Failure(name~, message~)
      }
  }
}

///|
/// - **Extension**: `Show` for `PlaywrightError` in `opraying/playwright/Errors`.
pub impl Show for PlaywrightError with fn output(self, logger) {
  logger.write_string(self.message())
}

///|
pub extend PlaywrightError with Show::{to_string, output}

///|
fn is_navigation(name : String, message : String) -> Bool {
  name == "NavigationError" ||
  message.contains("Navigation") ||
  message.contains("net::ERR_")
}
