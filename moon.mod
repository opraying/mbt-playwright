// Effect-style Playwright for MoonBit. MoonBit compiles to JS and calls
// `playwright-core`. `Effect`, `Layer`, and `Schema` come from opraying/effect.
// Browser and BrowserContext are the environment services. Page, Frame,
// Locator, and the input devices are values.

name = "opraying/playwright"

version = "0.1.0"

repository = "https://github.com/opraying/mbt-playwright"

readme = "README.md"

license = "Apache-2.0"

keywords = [ "playwright", "browser", "effect", "js", "ffi", "moonbit" ]

preferred_target = "js"

supported_targets = "js"

description = "Effect-style Playwright for MoonBit: handle values and Browser / BrowserContext services over playwright-core"

import {
  "opraying/effect@0.3.13",
  "moonbitlang/async@0.22.10",
}
