///|
async fn main {
  let options = @Model.LaunchOptions::make(headless=true, timeout=20000)
  let layer = @Playwright.Browser::layer(@Playwright.chromium(), options~)
  let goto_options = @Model.GotoOptions::make(
    wait_until=@Model.DomContentLoaded,
    timeout=20000,
  )
  let program = @Playwright.browser().flat_map(fn(browser) {
    browser
    .new_page()
    .flat_map(fn(page) {
      page
      .goto("https://example.com", options=goto_options)
      .flat_map(fn(response) {
        page
        .locator("h1")
        .inner_text()
        .map(fn(heading) {
          let status = match response {
            Some(value) => value.status()
            None => 0
          }
          println("\{status} \{heading}")
        })
      })
    })
  })
  program.provide_layer(layer) |> @Async.wait
}
