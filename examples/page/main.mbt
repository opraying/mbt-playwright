///|
/// Open a page on the Chromium layer, replace the document, then read it back
/// with locators. `Effect.gen` keeps the browser steps in one block; `bind`
/// is the suspension, and the final `match` is the assertion.
async fn main {
  let launch = @Model.LaunchOptions::make(headless=true, timeout=20000)
  let layer = @Playwright.Browser::layer(@Playwright.chromium(), options=launch)
  let html =
    #|<main>
    #|  <h1>Example</h1>
    #|  <button>Go</button>
    #|  <p>body</p>
    #|</main>
  let program : @Effect.Effect[
    Unit,
    @Errors.PlaywrightError,
    @Effect.Provided[@Playwright.Browser],
  ] = @Effect.gen(g => {
    let browser = @Playwright.browser().bind(g)
    let page = browser.new_page().bind(g)
    page.set_content(html).bind(g)
    let heading = page.get_by_role("heading").inner_text().bind(g)
    let paragraphs = page.locator("p").count().bind(g)
    let button_visible = page.get_by_role("button").is_visible().bind(g)
    let body_visible = page.get_by_text("body").is_visible().bind(g)
    let title = page.title().bind(g)
    let url = page.url()
    let connected = browser.is_connected()
    match (connected, heading, paragraphs, button_visible, body_visible) {
      (true, "Example", 1, true, true) =>
        println(
          "page: title=\{title} h1=\{heading} paragraphs=\{paragraphs} url=\{url}",
        )
      (connected, heading, paragraphs, button_visible, body_visible) =>
        abort(
          "page: connected=\{connected} h1=\{heading} paragraphs=\{paragraphs} button=\{button_visible} body=\{body_visible}",
        )
    }
  })
  try program.provide_layer(layer) |> @Async.wait catch {
    @Errors.PlaywrightError::Failure(message~, ..) =>
      println("page: Failure \{message}")
    @Errors.PlaywrightError::Timeout(message~) =>
      println("page: Timeout \{message}")
    @Errors.PlaywrightError::Closed(message~) =>
      println("page: Closed \{message}")
    @Errors.PlaywrightError::Navigation(message~, ..) =>
      println("page: Navigation \{message}")
    _ => println("page: other")
  }
}
