// Effect-style surface of playwright-core.
//
// Handles are values. Only Browser and BrowserContext are Effect services
// (see Playwright/layer.mbt). Option bags are Model structs, not raw
// TypeScript option types. A `scopeOf` entry is the same call, closed with
// the enclosing Scope.

const opt = (name, type) => ({ name, type, optional: true })
const req = (name, type) => ({ name, type })

export const handles = [
  "BrowserType",
  "Browser",
  "BrowserContext",
  "Page",
  "Frame",
  "FrameLocator",
  "Locator",
  "Keyboard",
  "Mouse",
  "Touchscreen",
  "Clock",
  "Tracing",
  "Request",
  "Response",
  "Dialog",
  "Download",
  "FileChooser",
  "Route",
  "ConsoleMessage",
]

const engines = [
  { fn: "chromium", module: "playwright-core", export: "chromium", ret: "BrowserType", sync: true, doc: "Chromium entry of `playwright-core`.", upstream: "chromium" },
  { fn: "firefox", module: "playwright-core", export: "firefox", ret: "BrowserType", sync: true, doc: "Firefox entry of `playwright-core`.", upstream: "firefox" },
  { fn: "webkit", module: "playwright-core", export: "webkit", ret: "BrowserType", sync: true, doc: "WebKit entry of `playwright-core`.", upstream: "webkit" },
  { recv: "BrowserType", name: "name", js: "name", ret: "String", sync: true, doc: "Engine name: `chromium`, `firefox`, or `webkit`.", upstream: "BrowserType.name" },
  { recv: "BrowserType", name: "launch", js: "launch", args: [opt("options", "LaunchOptions")], ret: "Browser", doc: "Launch a browser. The caller closes it.", upstream: "BrowserType.launch" },
  { recv: "BrowserType", name: "launch_scoped", scopeOf: "launch", doc: "Launch a browser and close it when the enclosing scope ends.", upstream: "BrowserType.launch" },
  { recv: "BrowserType", name: "connect_over_cdp", js: "connectOverCDP", args: [req("endpoint", "String"), opt("options", "ConnectOptions")], ret: "Browser", doc: "Attach to a running browser over the Chrome DevTools Protocol.", upstream: "BrowserType.connectOverCDP" },
  { recv: "BrowserType", name: "connect_over_cdp_scoped", scopeOf: "connect_over_cdp", doc: "Attach over CDP and close the connection when the enclosing scope ends.", upstream: "BrowserType.connectOverCDP" },
  { recv: "BrowserType", name: "launch_persistent_context", js: "launchPersistentContext", args: [req("user_data_dir", "String"), opt("options", "PersistentOptions")], ret: "BrowserContext", doc: "Launch a persistent profile. Closing the context closes the browser. An empty directory string asks Playwright for a temporary profile.", upstream: "BrowserType.launchPersistentContext" },
  { recv: "BrowserType", name: "launch_persistent_context_scoped", scopeOf: "launch_persistent_context", doc: "Launch a persistent context and close it when the enclosing scope ends.", upstream: "BrowserType.launchPersistentContext" },
]

const browser = [
  { recv: "Browser", name: "close", js: "close", ret: "Unit", doc: "Close the browser and its contexts.", upstream: "Browser.close" },
  { recv: "Browser", name: "version", js: "version", ret: "String", sync: true, doc: "Browser version string.", upstream: "Browser.version" },
  { recv: "Browser", name: "is_connected", js: "isConnected", ret: "Bool", sync: true, doc: "Whether the browser is still connected.", upstream: "Browser.isConnected" },
  { recv: "Browser", name: "engine", js: "browserType", ret: "BrowserType", sync: true, doc: "Browser type that launched this browser.", upstream: "Browser.browserType" },
  { recv: "Browser", name: "new_context", js: "newContext", args: [opt("options", "ContextOptions")], ret: "BrowserContext", doc: "Open a browser context. The caller closes it.", upstream: "Browser.newContext" },
  { recv: "Browser", name: "new_context_scoped", scopeOf: "new_context", doc: "Open a context and close it when the enclosing scope ends.", upstream: "Browser.newContext" },
  { recv: "Browser", name: "new_page", js: "newPage", args: [opt("options", "ContextOptions")], ret: "Page", doc: "Open a page in a fresh context. The caller closes it.", upstream: "Browser.newPage" },
  { recv: "Browser", name: "new_page_scoped", scopeOf: "new_page", doc: "Open a page and close it when the enclosing scope ends.", upstream: "Browser.newPage" },
  { recv: "Browser", name: "contexts", js: "contexts", ret: "Array[BrowserContext]", retArray: true, sync: true, doc: "All open browser contexts belonging to this browser.", upstream: "Browser.contexts" },
]

const context = [
  { recv: "BrowserContext", name: "close", js: "close", ret: "Unit", doc: "Close the context and its pages.", upstream: "BrowserContext.close" },
  { recv: "BrowserContext", name: "browser", js: "browser", ret: "Browser", retNull: true, sync: true, doc: "Owning browser, or `None` when the context is persistent and already closed.", upstream: "BrowserContext.browser" },
  { recv: "BrowserContext", name: "new_page", js: "newPage", ret: "Page", doc: "Open a page. The caller closes it.", upstream: "BrowserContext.newPage" },
  { recv: "BrowserContext", name: "new_page_scoped", scopeOf: "new_page", doc: "Open a page and close it when the enclosing scope ends.", upstream: "BrowserContext.newPage" },
  { recv: "BrowserContext", name: "pages", js: "pages", ret: "Array[Page]", retArray: true, sync: true, doc: "All open pages in this context.", upstream: "BrowserContext.pages" },
  { recv: "BrowserContext", name: "tracing", get: "tracing", ret: "Tracing", sync: true, doc: "Tracing controller for this context.", upstream: "BrowserContext.tracing" },
  { recv: "BrowserContext", name: "set_offline", js: "setOffline", args: [req("offline", "Bool")], ret: "Unit", doc: "Emulate offline mode.", upstream: "BrowserContext.setOffline" },
  { recv: "BrowserContext", name: "set_geolocation", js: "setGeolocation", args: [req("geolocation", "Geolocation")], ret: "Unit", doc: "Set the context geolocation.", upstream: "BrowserContext.setGeolocation" },
  { recv: "BrowserContext", name: "clear_cookies", js: "clearCookies", ret: "Unit", doc: "Clear all cookies in this context.", upstream: "BrowserContext.clearCookies" },
  { recv: "BrowserContext", name: "add_cookies", js: "addCookies", args: [req("cookies", "FixedArray[Cookie]")], ret: "Unit", doc: "Add cookies into this context.", upstream: "BrowserContext.addCookies" },
  { recv: "BrowserContext", name: "grant_permissions", js: "grantPermissions", args: [req("permissions", "FixedArray[String]")], ret: "Unit", doc: "Grant browser permissions to all origins in this context.", upstream: "BrowserContext.grantPermissions" },
  { recv: "BrowserContext", name: "clear_permissions", js: "clearPermissions", ret: "Unit", doc: "Reset granted permissions in this context.", upstream: "BrowserContext.clearPermissions" },
  { recv: "BrowserContext", name: "add_init_script", js: "addInitScript", args: [req("script", "String")], ret: "Unit", doc: "Run JavaScript on every new document in this context before page scripts execute.", upstream: "BrowserContext.addInitScript" },
  { recv: "BrowserContext", name: "set_extra_http_headers", js: "setExtraHTTPHeaders", args: [req("headers", "Map[String, String]")], ret: "Unit", doc: "Set extra HTTP headers for every request in this context.", upstream: "BrowserContext.setExtraHTTPHeaders" },
]

const queries = (recv) => [
  { recv, name: "locator", js: "locator", args: [req("selector", "String")], ret: "Locator", sync: true, doc: "Locator for `selector`.", upstream: `${recv}.locator` },
  { recv, name: "frame_locator", js: "frameLocator", args: [req("selector", "String")], ret: "FrameLocator", sync: true, doc: "Frame locator for `selector`.", upstream: `${recv}.frameLocator` },
  { recv, name: "get_by_role", js: "getByRole", args: [req("role", "String"), opt("options", "RoleOptions")], ret: "Locator", sync: true, doc: "Locator for an ARIA role.", upstream: `${recv}.getByRole` },
  { recv, name: "get_by_text", js: "getByText", args: [req("text", "String"), opt("options", "TextOptions")], ret: "Locator", sync: true, doc: "Locator for text.", upstream: `${recv}.getByText` },
  { recv, name: "get_by_label", js: "getByLabel", args: [req("text", "String"), opt("options", "TextOptions")], ret: "Locator", sync: true, doc: "Locator for a label.", upstream: `${recv}.getByLabel` },
  { recv, name: "get_by_placeholder", js: "getByPlaceholder", args: [req("text", "String"), opt("options", "TextOptions")], ret: "Locator", sync: true, doc: "Locator for a placeholder.", upstream: `${recv}.getByPlaceholder` },
  { recv, name: "get_by_test_id", js: "getByTestId", args: [req("test_id", "String")], ret: "Locator", sync: true, doc: "Locator for `data-testid`.", upstream: `${recv}.getByTestId` },
]

const page = [
  { recv: "Page", name: "close", js: "close", ret: "Unit", doc: "Close the page.", upstream: "Page.close" },
  { recv: "Page", name: "goto", js: "goto", args: [req("url", "String"), opt("options", "GotoOptions")], ret: "Response", retNull: true, doc: "Navigate. `None` when the navigation produces no response.", upstream: "Page.goto" },
  { recv: "Page", name: "reload", js: "reload", args: [opt("options", "GotoOptions")], ret: "Response", retNull: true, doc: "Reload the page.", upstream: "Page.reload" },
  { recv: "Page", name: "go_back", js: "goBack", args: [opt("options", "GotoOptions")], ret: "Response", retNull: true, doc: "History back. `None` when there is no previous entry.", upstream: "Page.goBack" },
  { recv: "Page", name: "go_forward", js: "goForward", args: [opt("options", "GotoOptions")], ret: "Response", retNull: true, doc: "History forward. `None` when there is no next entry.", upstream: "Page.goForward" },
  { recv: "Page", name: "title", js: "title", ret: "String", doc: "Document title.", upstream: "Page.title" },
  { recv: "Page", name: "url", js: "url", ret: "String", sync: true, doc: "Current URL.", upstream: "Page.url" },
  { recv: "Page", name: "content", js: "content", ret: "String", doc: "Full HTML of the page.", upstream: "Page.content" },
  { recv: "Page", name: "set_content", js: "setContent", args: [req("html", "String"), opt("options", "GotoOptions")], ret: "Unit", doc: "Replace the document with `html`.", upstream: "Page.setContent" },
  { recv: "Page", name: "bring_to_front", js: "bringToFront", ret: "Unit", doc: "Bring the page to front.", upstream: "Page.bringToFront" },
  { recv: "Page", name: "wait_for_load_state", js: "waitForLoadState", args: [opt("state", "WaitUntil"), opt("options", "TimeoutOptions")], ret: "Unit", doc: "Wait until the load state.", upstream: "Page.waitForLoadState" },
  { recv: "Page", name: "wait_for_url", js: "waitForURL", args: [req("url", "String"), opt("options", "GotoOptions")], ret: "Unit", doc: "Wait for the main frame URL to match `url`.", upstream: "Page.waitForURL" },
  { recv: "Page", name: "wait_for_request", js: "waitForRequest", args: [req("url", "String"), opt("options", "TimeoutOptions")], ret: "Request", doc: "Wait for the matching request.", upstream: "Page.waitForRequest" },
  { recv: "Page", name: "wait_for_response", js: "waitForResponse", args: [req("url", "String"), opt("options", "TimeoutOptions")], ret: "Response", doc: "Wait for the matching response.", upstream: "Page.waitForResponse" },
  { recv: "Page", name: "wait_for_function", js: "waitForFunction", waitFn: true, args: [req("expression", "String"), opt("options", "WaitForFunctionOptions")], ret: "Unit", doc: "Wait until `expression` returns a truthy value in the page.", upstream: "Page.waitForFunction" },
  { recv: "Page", name: "evaluate_json", eval: true, args: [req("source", "String")], ret: "String", doc: "Evaluate `source` in the page and return JSON text. `undefined` becomes `null`.", upstream: "Page.evaluate" },
  { recv: "Page", name: "screenshot", js: "screenshot", args: [opt("options", "ScreenshotOptions")], ret: "Bytes", doc: "Capture a screenshot of the page as encoded bytes.", upstream: "Page.screenshot" },
  { recv: "Page", name: "pdf", js: "pdf", args: [opt("options", "PdfOptions")], ret: "Bytes", doc: "Generate a PDF of the page as bytes (Headless Chromium).", upstream: "Page.pdf" },
  { recv: "Page", name: "add_init_script", js: "addInitScript", args: [req("script", "String")], ret: "Unit", doc: "Add a script evaluated before scripts run on every navigation.", upstream: "Page.addInitScript" },
  { recv: "Page", name: "set_extra_http_headers", js: "setExtraHTTPHeaders", args: [req("headers", "Map[String, String]")], ret: "Unit", doc: "Set extra HTTP headers sent on every request from this page.", upstream: "Page.setExtraHTTPHeaders" },
  { recv: "Page", name: "set_viewport", js: "setViewportSize", args: [req("viewport", "Viewport")], ret: "Unit", doc: "Set the viewport size.", upstream: "Page.setViewportSize" },
  { recv: "Page", name: "main_frame", js: "mainFrame", ret: "Frame", sync: true, doc: "Main frame of the page.", upstream: "Page.mainFrame" },
  { recv: "Page", name: "context", js: "context", ret: "BrowserContext", sync: true, doc: "Owning context.", upstream: "Page.context" },
  { recv: "Page", name: "keyboard", get: "keyboard", ret: "Keyboard", sync: true, doc: "Keyboard for this page.", upstream: "Page.keyboard" },
  { recv: "Page", name: "mouse", get: "mouse", ret: "Mouse", sync: true, doc: "Mouse for this page.", upstream: "Page.mouse" },
  { recv: "Page", name: "touchscreen", get: "touchscreen", ret: "Touchscreen", sync: true, doc: "Touchscreen for this page.", upstream: "Page.touchscreen" },
  { recv: "Page", name: "clock", get: "clock", ret: "Clock", sync: true, doc: "Clock for this page.", upstream: "Page.clock" },
  ...queries("Page"),
  { recv: "Page", name: "wait_for_dialog", event: "dialog", ret: "Dialog", doc: "Next dialog opened by the page.", upstream: "Page.waitForEvent" },
  { recv: "Page", name: "wait_for_download", event: "download", ret: "Download", doc: "Next download started by the page.", upstream: "Page.waitForEvent" },
  { recv: "Page", name: "wait_for_file_chooser", event: "filechooser", ret: "FileChooser", doc: "Next file chooser opened by the page.", upstream: "Page.waitForEvent" },
  { recv: "Page", name: "wait_for_popup", event: "popup", ret: "Page", doc: "Next popup page.", upstream: "Page.waitForEvent" },
]

const frame = [
  { recv: "Frame", name: "goto", js: "goto", args: [req("url", "String"), opt("options", "GotoOptions")], ret: "Response", retNull: true, doc: "Navigate this frame.", upstream: "Frame.goto" },
  { recv: "Frame", name: "title", js: "title", ret: "String", doc: "Frame document title.", upstream: "Frame.title" },
  { recv: "Frame", name: "url", js: "url", ret: "String", sync: true, doc: "Frame URL.", upstream: "Frame.url" },
  { recv: "Frame", name: "name", js: "name", ret: "String", sync: true, doc: "Frame name.", upstream: "Frame.name" },
  { recv: "Frame", name: "content", js: "content", ret: "String", doc: "HTML of the frame.", upstream: "Frame.content" },
  { recv: "Frame", name: "page", js: "page", ret: "Page", sync: true, doc: "Page that owns the frame.", upstream: "Frame.page" },
  { recv: "Frame", name: "evaluate_json", eval: true, args: [req("source", "String")], ret: "String", doc: "Evaluate `source` in the frame and return JSON text.", upstream: "Frame.evaluate" },
  { recv: "Frame", name: "wait_for_function", js: "waitForFunction", waitFn: true, args: [req("expression", "String"), opt("options", "WaitForFunctionOptions")], ret: "Unit", doc: "Wait until `expression` returns a truthy value in the frame.", upstream: "Frame.waitForFunction" },
  { recv: "Frame", name: "wait_for_url", js: "waitForURL", args: [req("url", "String"), opt("options", "GotoOptions")], ret: "Unit", doc: "Wait for the frame URL to match `url`.", upstream: "Frame.waitForURL" },
  ...queries("Frame"),
]

const frameLocator = [
  { recv: "FrameLocator", name: "locator", js: "locator", args: [req("selector", "String")], ret: "Locator", sync: true, doc: "Locator inside the frame.", upstream: "FrameLocator.locator" },
  { recv: "FrameLocator", name: "frame_locator", js: "frameLocator", args: [req("selector", "String")], ret: "FrameLocator", sync: true, doc: "Nested frame locator.", upstream: "FrameLocator.frameLocator" },
  { recv: "FrameLocator", name: "first", js: "first", ret: "FrameLocator", sync: true, doc: "First matching frame.", upstream: "FrameLocator.first" },
  { recv: "FrameLocator", name: "last", js: "last", ret: "FrameLocator", sync: true, doc: "Last matching frame.", upstream: "FrameLocator.last" },
  { recv: "FrameLocator", name: "nth", js: "nth", args: [req("index", "Int")], ret: "FrameLocator", sync: true, doc: "Nth matching frame.", upstream: "FrameLocator.nth" },
  { recv: "FrameLocator", name: "get_by_role", js: "getByRole", args: [req("role", "String"), opt("options", "RoleOptions")], ret: "Locator", sync: true, doc: "Locator for an ARIA role inside the frame.", upstream: "FrameLocator.getByRole" },
  { recv: "FrameLocator", name: "get_by_text", js: "getByText", args: [req("text", "String"), opt("options", "TextOptions")], ret: "Locator", sync: true, doc: "Locator for text inside the frame.", upstream: "FrameLocator.getByText" },
]

const locator = [
  { recv: "Locator", name: "locator", js: "locator", args: [req("selector", "String")], ret: "Locator", sync: true, doc: "Locator relative to this one.", upstream: "Locator.locator" },
  { recv: "Locator", name: "first", js: "first", ret: "Locator", sync: true, doc: "First match.", upstream: "Locator.first" },
  { recv: "Locator", name: "last", js: "last", ret: "Locator", sync: true, doc: "Last match.", upstream: "Locator.last" },
  { recv: "Locator", name: "nth", js: "nth", args: [req("index", "Int")], ret: "Locator", sync: true, doc: "Nth match.", upstream: "Locator.nth" },
  { recv: "Locator", name: "get_by_role", js: "getByRole", args: [req("role", "String"), opt("options", "RoleOptions")], ret: "Locator", sync: true, doc: "Role locator relative to this one.", upstream: "Locator.getByRole" },
  { recv: "Locator", name: "get_by_text", js: "getByText", args: [req("text", "String"), opt("options", "TextOptions")], ret: "Locator", sync: true, doc: "Text locator relative to this one.", upstream: "Locator.getByText" },
  { recv: "Locator", name: "get_by_test_id", js: "getByTestId", args: [req("test_id", "String")], ret: "Locator", sync: true, doc: "Test-id locator relative to this one.", upstream: "Locator.getByTestId" },
  { recv: "Locator", name: "click", js: "click", args: [opt("options", "ClickOptions")], ret: "Unit", doc: "Click the locator.", upstream: "Locator.click" },
  { recv: "Locator", name: "dblclick", js: "dblclick", args: [opt("options", "ClickOptions")], ret: "Unit", doc: "Double-click the locator.", upstream: "Locator.dblclick" },
  { recv: "Locator", name: "hover", js: "hover", args: [opt("options", "FillOptions")], ret: "Unit", doc: "Hover the locator. `FillOptions` carries `force` and `timeout`.", upstream: "Locator.hover" },
  { recv: "Locator", name: "fill", js: "fill", args: [req("value", "String"), opt("options", "FillOptions")], ret: "Unit", doc: "Fill an input.", upstream: "Locator.fill" },
  { recv: "Locator", name: "press", js: "press", args: [req("key", "String"), opt("options", "PressOptions")], ret: "Unit", doc: "Press a key on the locator.", upstream: "Locator.press" },
  { recv: "Locator", name: "type_text", js: "type", args: [req("text", "String"), opt("options", "TypeOptions")], ret: "Unit", doc: "Type text into the locator.", upstream: "Locator.type" },
  { recv: "Locator", name: "check", js: "check", args: [opt("options", "CheckOptions")], ret: "Unit", doc: "Check a checkbox or radio.", upstream: "Locator.check" },
  { recv: "Locator", name: "uncheck", js: "uncheck", args: [opt("options", "CheckOptions")], ret: "Unit", doc: "Uncheck a checkbox.", upstream: "Locator.uncheck" },
  { recv: "Locator", name: "focus", js: "focus", args: [opt("options", "TimeoutOptions")], ret: "Unit", doc: "Focus the locator.", upstream: "Locator.focus" },
  { recv: "Locator", name: "blur", js: "blur", args: [opt("options", "TimeoutOptions")], ret: "Unit", doc: "Blur the locator.", upstream: "Locator.blur" },
  { recv: "Locator", name: "select_option", js: "selectOption", args: [req("value", "String")], ret: "Unit", doc: "Select the option whose value is `value`.", upstream: "Locator.selectOption" },
  { recv: "Locator", name: "wait_for", js: "waitFor", args: [opt("options", "LocatorWaitOptions")], ret: "Unit", doc: "Wait until the locator reaches `state`.", upstream: "Locator.waitFor" },
  { recv: "Locator", name: "count", js: "count", ret: "Int", doc: "Number of matches.", upstream: "Locator.count" },
  { recv: "Locator", name: "text_content", js: "textContent", args: [opt("options", "TimeoutOptions")], ret: "String", retNull: true, doc: "Text content, or `None`.", upstream: "Locator.textContent" },
  { recv: "Locator", name: "inner_text", js: "innerText", args: [opt("options", "TimeoutOptions")], ret: "String", doc: "Inner text.", upstream: "Locator.innerText" },
  { recv: "Locator", name: "inner_html", js: "innerHTML", args: [opt("options", "TimeoutOptions")], ret: "String", doc: "Inner HTML.", upstream: "Locator.innerHTML" },
  { recv: "Locator", name: "input_value", js: "inputValue", args: [opt("options", "TimeoutOptions")], ret: "String", doc: "Input value.", upstream: "Locator.inputValue" },
  { recv: "Locator", name: "get_attribute", js: "getAttribute", args: [req("name", "String"), opt("options", "TimeoutOptions")], ret: "String", retNull: true, doc: "Attribute value, or `None` when absent.", upstream: "Locator.getAttribute" },
  { recv: "Locator", name: "is_visible", js: "isVisible", args: [opt("options", "TimeoutOptions")], ret: "Bool", doc: "Whether the locator is visible.", upstream: "Locator.isVisible" },
  { recv: "Locator", name: "is_enabled", js: "isEnabled", args: [opt("options", "TimeoutOptions")], ret: "Bool", doc: "Whether the locator is enabled.", upstream: "Locator.isEnabled" },
  { recv: "Locator", name: "is_checked", js: "isChecked", args: [opt("options", "TimeoutOptions")], ret: "Bool", doc: "Whether the locator is checked.", upstream: "Locator.isChecked" },
  { recv: "Locator", name: "screenshot", js: "screenshot", args: [opt("options", "ScreenshotOptions")], ret: "Bytes", doc: "Capture a screenshot of the element.", upstream: "Locator.screenshot" },
  { recv: "Locator", name: "set_input_files", js: "setInputFiles", args: [req("files", "FixedArray[String]")], ret: "Unit", doc: "Set files on a file `<input>` element.", upstream: "Locator.setInputFiles" },
  { recv: "Locator", name: "all", js: "all", ret: "Array[Locator]", retArray: true, doc: "Resolve all matching locators.", upstream: "Locator.all" },
  { recv: "Locator", name: "all_inner_texts", js: "allInnerTexts", ret: "Array[String]", retArray: true, doc: "Inner text for every matching element.", upstream: "Locator.allInnerTexts" },
  { recv: "Locator", name: "all_text_contents", js: "allTextContents", ret: "Array[String]", retArray: true, doc: "Text content for every matching element.", upstream: "Locator.allTextContents" },
]

const input = [
  { recv: "Keyboard", name: "down", js: "down", args: [req("key", "String")], ret: "Unit", doc: "Hold a key.", upstream: "Keyboard.down" },
  { recv: "Keyboard", name: "up", js: "up", args: [req("key", "String")], ret: "Unit", doc: "Release a key.", upstream: "Keyboard.up" },
  { recv: "Keyboard", name: "press", js: "press", args: [req("key", "String"), opt("options", "PressOptions")], ret: "Unit", doc: "Press and release a key.", upstream: "Keyboard.press" },
  { recv: "Keyboard", name: "type_text", js: "type", args: [req("text", "String"), opt("options", "TypeOptions")], ret: "Unit", doc: "Type text.", upstream: "Keyboard.type" },
  { recv: "Keyboard", name: "insert_text", js: "insertText", args: [req("text", "String")], ret: "Unit", doc: "Insert text without key events.", upstream: "Keyboard.insertText" },
  { recv: "Mouse", name: "click", js: "click", args: [req("x", "Double"), req("y", "Double"), opt("options", "ClickOptions")], ret: "Unit", doc: "Click at a viewport point.", upstream: "Mouse.click" },
  { recv: "Mouse", name: "dblclick", js: "dblclick", args: [req("x", "Double"), req("y", "Double"), opt("options", "ClickOptions")], ret: "Unit", doc: "Double-click at a viewport point.", upstream: "Mouse.dblclick" },
  { recv: "Mouse", name: "move_to", js: "move", args: [req("x", "Double"), req("y", "Double")], ret: "Unit", doc: "Move the mouse.", upstream: "Mouse.move" },
  { recv: "Mouse", name: "down", js: "down", args: [opt("options", "MousePressOptions")], ret: "Unit", doc: "Press a mouse button.", upstream: "Mouse.down" },
  { recv: "Mouse", name: "up", js: "up", args: [opt("options", "MousePressOptions")], ret: "Unit", doc: "Release a mouse button.", upstream: "Mouse.up" },
  { recv: "Mouse", name: "wheel", js: "wheel", args: [req("delta_x", "Double"), req("delta_y", "Double")], ret: "Unit", doc: "Scroll the mouse wheel.", upstream: "Mouse.wheel" },
  { recv: "Touchscreen", name: "tap", js: "tap", args: [req("x", "Double"), req("y", "Double")], ret: "Unit", doc: "Tap a viewport point.", upstream: "Touchscreen.tap" },
]

const clock = [
  { recv: "Clock", name: "install", js: "install", args: [opt("options", "ClockTimeOptions")], ret: "Unit", doc: "Install the fake clock.", upstream: "Clock.install" },
  { recv: "Clock", name: "fast_forward", js: "fastForward", args: [req("ticks", "String")], ret: "Unit", doc: "Advance the clock. `ticks` is a number of milliseconds or a string such as `\"30s\"`.", upstream: "Clock.fastForward" },
  { recv: "Clock", name: "pause_at", js: "pauseAt", args: [req("time", "String")], ret: "Unit", doc: "Pause at a time string.", upstream: "Clock.pauseAt" },
  { recv: "Clock", name: "resume_clock", js: "resume", ret: "Unit", doc: "Resume the clock.", upstream: "Clock.resume" },
  { recv: "Clock", name: "run_for", js: "runFor", args: [req("ticks", "String")], ret: "Unit", doc: "Run the clock for `ticks`.", upstream: "Clock.runFor" },
  { recv: "Clock", name: "set_fixed_time", js: "setFixedTime", args: [req("time", "String")], ret: "Unit", doc: "Fix the clock at `time`.", upstream: "Clock.setFixedTime" },
  { recv: "Clock", name: "set_system_time", js: "setSystemTime", args: [req("time", "String")], ret: "Unit", doc: "Set the system time.", upstream: "Clock.setSystemTime" },
]

const tracing = [
  { recv: "Tracing", name: "start", js: "start", args: [opt("options", "TracingStartOptions")], ret: "Unit", doc: "Start a trace.", upstream: "Tracing.start" },
  { recv: "Tracing", name: "stop", js: "stop", args: [req("options", "TracingStopOptions")], ret: "Unit", doc: "Stop the trace and write it to `path`.", upstream: "Tracing.stop" },
  { recv: "Tracing", name: "start_chunk", js: "startChunk", ret: "Unit", doc: "Start a trace chunk.", upstream: "Tracing.startChunk" },
  { recv: "Tracing", name: "stop_chunk", js: "stopChunk", ret: "String", doc: "Stop the chunk and return its path.", upstream: "Tracing.stopChunk" },
]

const network = [
  { recv: "Request", name: "url", js: "url", ret: "String", sync: true, doc: "Request URL.", upstream: "Request.url" },
  { recv: "Request", name: "http_method", js: "method", ret: "String", sync: true, doc: "HTTP method.", upstream: "Request.method" },
  { recv: "Request", name: "resource_type", js: "resourceType", ret: "String", sync: true, doc: "Resource type as the renderer classified it.", upstream: "Request.resourceType" },
  { recv: "Request", name: "is_navigation_request", js: "isNavigationRequest", ret: "Bool", sync: true, doc: "Whether this request drives a navigation.", upstream: "Request.isNavigationRequest" },
  { recv: "Request", name: "post_data", js: "postData", ret: "String", retNull: true, sync: true, doc: "POST body, or `None`.", upstream: "Request.postData" },
  { recv: "Request", name: "response", js: "response", ret: "Response", retNull: true, doc: "Matching response, or `None` when the request failed.", upstream: "Request.response" },
  { recv: "Request", name: "all_headers", js: "allHeaders", ret: "Map[String, String]", doc: "All request headers (case-insensitive map keys lowercased).", upstream: "Request.allHeaders" },
  { recv: "Response", name: "url", js: "url", ret: "String", sync: true, doc: "Response URL.", upstream: "Response.url" },
  { recv: "Response", name: "status", js: "status", ret: "Int", sync: true, doc: "HTTP status.", upstream: "Response.status" },
  { recv: "Response", name: "ok", js: "ok", ret: "Bool", sync: true, doc: "Whether the status is in the successful range.", upstream: "Response.ok" },
  { recv: "Response", name: "status_text", js: "statusText", ret: "String", sync: true, doc: "HTTP status text.", upstream: "Response.statusText" },
  { recv: "Response", name: "request", js: "request", ret: "Request", sync: true, doc: "Request that produced this response.", upstream: "Response.request" },
  { recv: "Response", name: "text", js: "text", ret: "String", doc: "Response body as text.", upstream: "Response.text" },
  { recv: "Response", name: "body", js: "body", ret: "Bytes", doc: "Response body as bytes.", upstream: "Response.body" },
  { recv: "Response", name: "header_value", js: "headerValue", args: [req("name", "String")], ret: "String", retNull: true, doc: "Header value, or `None`.", upstream: "Response.headerValue" },
  { recv: "Response", name: "all_headers", js: "allHeaders", ret: "Map[String, String]", doc: "All response headers.", upstream: "Response.allHeaders" },
  { recv: "Route", name: "request", js: "request", ret: "Request", sync: true, doc: "Request intercepted by this route.", upstream: "Route.request" },
]

const consoleMessages = [
  { recv: "ConsoleMessage", name: "text", js: "text", ret: "String", sync: true, doc: "Console message text.", upstream: "ConsoleMessage.text" },
  { recv: "ConsoleMessage", name: "kind", js: "type", ret: "String", sync: true, doc: "Console message kind (`log`, `warning`, `error`, etc.).", upstream: "ConsoleMessage.type" },
]

const dialogs = [
  { recv: "Dialog", name: "message", js: "message", ret: "String", sync: true, doc: "Dialog message.", upstream: "Dialog.message" },
  { recv: "Dialog", name: "kind", js: "type", ret: "String", sync: true, doc: "Dialog type: alert, beforeunload, confirm, or prompt.", upstream: "Dialog.type" },
  { recv: "Dialog", name: "accept", js: "accept", args: [opt("prompt", "String")], ret: "Unit", doc: "Accept the dialog.", upstream: "Dialog.accept" },
  { recv: "Dialog", name: "dismiss", js: "dismiss", ret: "Unit", doc: "Dismiss the dialog.", upstream: "Dialog.dismiss" },
  { recv: "Download", name: "url", js: "url", ret: "String", sync: true, doc: "Download URL.", upstream: "Download.url" },
  { recv: "Download", name: "suggested_filename", js: "suggestedFilename", ret: "String", sync: true, doc: "Suggested file name.", upstream: "Download.suggestedFilename" },
  { recv: "Download", name: "path", js: "path", ret: "String", retNull: true, doc: "Local path after the download finishes, or `None` when it failed.", upstream: "Download.path" },
  { recv: "Download", name: "cancel", js: "cancel", ret: "Unit", doc: "Cancel the download.", upstream: "Download.cancel" },
  { recv: "FileChooser", name: "is_multiple", js: "isMultiple", ret: "Bool", sync: true, doc: "Whether the chooser accepts multiple files.", upstream: "FileChooser.isMultiple" },
  { recv: "FileChooser", name: "set_file", js: "setFiles", args: [req("path", "String")], ret: "Unit", doc: "Choose one file.", upstream: "FileChooser.setFiles" },
]

export const groups = [
  ["engine", engines],
  ["browser", browser],
  ["browser_context", context],
  ["page", page],
  ["frame", frame],
  ["frame_locator", frameLocator],
  ["locator", locator],
  ["input", input],
  ["clock", clock],
  ["tracing", tracing],
  ["network", network],
  ["console", consoleMessages],
  ["dialog", dialogs],
]
