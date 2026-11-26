///|
async fn main {
  let options = @Model.LaunchOptions::make(executable_path="/no/such/browser")
  try {
    ignore(@Playwright.chromium().launch(options~) |> @Async.wait)
    println("ok")
  } catch {
    @Errors.PlaywrightError::Failure(_) => println("fail:Failure")
    @Errors.PlaywrightError::Timeout(_) => println("fail:Timeout")
    @Errors.PlaywrightError::Closed(_) => println("fail:Closed")
    @Errors.PlaywrightError::Navigation(_) => println("fail:Navigation")
    _ => println("fail:other")
  }
}
