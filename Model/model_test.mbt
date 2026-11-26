///|
test "wait-until wire values match playwright" {
  assert_eq(@Model.WaitUntil::wire(@Model.Load), "load")
  assert_eq(@Model.WaitUntil::wire(@Model.NetworkIdle), "networkidle")
  assert_eq(@Model.ColorScheme::wire(@Model.NoPreference), "no-preference")
  assert_eq(@Model.LocatorState::wire(@Model.Visible), "visible")
}

///|
test "make fills only the fields you pass" {
  let options = @Model.LaunchOptions::make(headless=true, slow_mo=50)
  assert_eq(options.headless, Some(true))
  assert_eq(options.slow_mo, Some(50))
  assert_eq(options.timeout, None)
  let goto = @Model.GotoOptions::make(wait_until=@Model.DomContentLoaded)
  assert_eq(goto.wait_until.map(fn(v) { v.wire() }), Some("domcontentloaded"))
  assert_eq(goto.timeout, None)
}
