///|
/// - **Extension**: Playwright option enums. `wire` is the string `playwright-core` expects.

///|
pub(all) enum WaitUntil {
  Load
  DomContentLoaded
  NetworkIdle
  Commit
}

///|
/// - **Extension**: wire string for `playwright-core` in `opraying/playwright/Model`.
pub fn WaitUntil::wire(self : WaitUntil) -> String {
  match self {
    Load => "load"
    DomContentLoaded => "domcontentloaded"
    NetworkIdle => "networkidle"
    Commit => "commit"
  }
}

///|
pub(all) enum ColorScheme {
  Light
  Dark
  NoPreference
}

///|
/// - **Extension**: wire string for `playwright-core` in `opraying/playwright/Model`.
pub fn ColorScheme::wire(self : ColorScheme) -> String {
  match self {
    Light => "light"
    Dark => "dark"
    NoPreference => "no-preference"
  }
}

///|
pub(all) enum MouseButton {
  Left
  Right
  Middle
}

///|
/// - **Extension**: wire string for `playwright-core` in `opraying/playwright/Model`.
pub fn MouseButton::wire(self : MouseButton) -> String {
  match self {
    Left => "left"
    Right => "right"
    Middle => "middle"
  }
}

///|
/// State `Locator.waitFor` accepts.
///
pub(all) enum LocatorState {
  Attached
  Detached
  Visible
  Hidden
}

///|
/// - **Extension**: wire string for `playwright-core` in `opraying/playwright/Model`.
pub fn LocatorState::wire(self : LocatorState) -> String {
  match self {
    Attached => "attached"
    Detached => "detached"
    Visible => "visible"
    Hidden => "hidden"
  }
}

///|
pub(all) enum ScreenshotType {
  Png
  Jpeg
}

///|
/// - **Extension**: wire string for `playwright-core` in `opraying/playwright/Model`.
pub fn ScreenshotType::wire(self : ScreenshotType) -> String {
  match self {
    Png => "png"
    Jpeg => "jpeg"
  }
}

///|
pub(all) enum SameSite {
  Strict
  Lax
  NoneSite
}

///|
/// - **Extension**: wire string for `playwright-core` in `opraying/playwright/Model`.
pub fn SameSite::wire(self : SameSite) -> String {
  match self {
    Strict => "Strict"
    Lax => "Lax"
    NoneSite => "None"
  }
}

///|
/// Decode a Playwright cookie `sameSite` wire value.
///
/// - **Extension**: enum decoder for `playwright-core` in `opraying/playwright/Model`.
pub fn SameSite::from_wire(wire : String) -> SameSite? {
  match wire {
    "Strict" => Some(Strict)
    "Lax" => Some(Lax)
    "None" => Some(NoneSite)
    _ => None
  }
}
