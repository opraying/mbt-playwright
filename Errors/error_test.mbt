///|
test "timeout and closed keep their variants" {
  let timeout = @Errors.PlaywrightError::from_name(
    "TimeoutError", "Timeout 30000ms exceeded",
  )
  match timeout {
    @Errors.PlaywrightError::Timeout(message~) =>
      assert_eq(message, "Timeout 30000ms exceeded")
    _ => abort("expected Timeout")
  }
  let closed = @Errors.PlaywrightError::from_name(
    "TargetClosedError", "Target closed",
  )
  match closed {
    @Errors.PlaywrightError::Closed(_) => ()
    _ => abort("expected Closed")
  }
}

///|
test "navigation is not a bare failure" {
  let nav = @Errors.PlaywrightError::from_name(
    "Error", "Navigation failed: net::ERR_NAME_NOT_RESOLVED",
  )
  match nav {
    @Errors.PlaywrightError::Navigation(message~, url~) => {
      assert_eq(url, None)
      assert_eq(message.contains("net::ERR_"), true)
    }
    _ => abort("expected Navigation")
  }
}

///|
test "unknown names stay failures" {
  let err = @Errors.PlaywrightError::from_name(
    "Error", "element is not visible",
  )
  match err {
    @Errors.PlaywrightError::Failure(name~, message~) => {
      assert_eq(name, "Error")
      assert_eq(message, "element is not visible")
    }
    _ => abort("expected Failure")
  }
}
