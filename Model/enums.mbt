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
