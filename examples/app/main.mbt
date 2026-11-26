///|
/// Offline surface of the binding: three engines, launch options, and the
/// `WaitUntil` wire enum. Nothing is launched.
fn describe_wait(wait : @Model.WaitUntil) -> String {
  match wait {
    @Model.WaitUntil::Load => "load"
    @Model.WaitUntil::DomContentLoaded => "domcontentloaded"
    @Model.WaitUntil::NetworkIdle => "networkidle"
    @Model.WaitUntil::Commit => "commit"
  }
}

///|
fn main {
  let engines = [
    @Playwright.chromium(),
    @Playwright.firefox(),
    @Playwright.webkit(),
  ]
  let names = engines.map(fn(engine) { engine.name() }).join(",")
  let launch = @Model.LaunchOptions::make(headless=true, timeout=15000)
  let headless = match launch.headless {
    Some(true) => "headless"
    Some(false) => "headed"
    None => "default"
  }
  let timeout = match launch.timeout {
    Some(ms) => ms
    None => 0
  }
  let wait = @Model.WaitUntil::DomContentLoaded
  let viewport = @Model.Viewport::make(1280, 720)
  let scheme = @Model.ColorScheme::Dark
  let wire_ok = describe_wait(wait) == wait.wire()
  println("engines=\{names}")
  println("launch=\{headless} timeout=\{timeout} wire_ok=\{wire_ok}")
  println(
    "wait=\{describe_wait(wait)} scheme=\{scheme.wire()} viewport=\{viewport.width}x\{viewport.height}",
  )
}
