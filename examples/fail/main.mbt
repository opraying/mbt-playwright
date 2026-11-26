///|
async fn main {
  let options = @Model.LaunchOptions::make(executable_path="/no/such/browser")
  try {
    ignore(@Playwright.chromium().launch(options~) |> @Async.wait)
    println("ok")
  } catch {
    @Errors.PlaywrightError::Failure(name~, message~) =>
      match message {
        msg if msg.contains("Executable") || msg.contains("launch") =>
          println("fail:Failure")
        _ => println("fail:Failure \{name}")
      }
    @Errors.PlaywrightError::Timeout(message~) =>
      println("fail:Timeout \{message}")
    @Errors.PlaywrightError::Closed(message~) =>
      println("fail:Closed \{message}")
    @Errors.PlaywrightError::Navigation(message~, ..) =>
      println("fail:Navigation \{message}")
    _ => println("fail:other")
  }
}
