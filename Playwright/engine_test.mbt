///|
test "engine names come from playwright-core" {
  assert_eq(@Playwright.chromium().name(), "chromium")
  assert_eq(@Playwright.firefox().name(), "firefox")
  assert_eq(@Playwright.webkit().name(), "webkit")
}
