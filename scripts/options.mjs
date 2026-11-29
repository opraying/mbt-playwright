// Option structs. `wire` is the Playwright object key when it is not the field name.
// The generator writes Model/options.generated.mbt from this table. MoonBit
// sources do not carry codegen annotations.

const f = (name, type, wire) => ({ name, type, key: wire ?? name })

export const enumTypes = new Set([
  "WaitUntil",
  "ColorScheme",
  "MouseButton",
  "LocatorState",
  "ScreenshotType",
  "SameSite",
])

export const optionTypes = {
  Viewport: {
    doc: "Viewport size in CSS pixels.",
    fields: [f("width", "Int"), f("height", "Int")],
  },
  Proxy: {
    doc: "Network proxy passed to the browser.",
    fields: [
      f("server", "String"),
      f("username", "String?"),
      f("password", "String?"),
      f("bypass", "String?"),
    ],
  },
  Geolocation: {
    doc: "Geolocation override.",
    fields: [f("latitude", "Double"), f("longitude", "Double"), f("accuracy", "Double?")],
  },
  HttpCredentials: {
    doc: "HTTP authentication credentials.",
    fields: [f("username", "String"), f("password", "String"), f("origin", "String?")],
  },
  LaunchOptions: {
    doc: "Browser launch options. An omitted field is left unset.",
    fields: [
      f("headless", "Bool?"),
      f("timeout", "Int?"),
      f("slow_mo", "Int?", "slowMo"),
      f("args", "FixedArray[String]?"),
      f("executable_path", "String?", "executablePath"),
      f("proxy", "Proxy?"),
      f("downloads_path", "String?", "downloadsPath"),
      f("channel", "String?"),
      f("chromium_sandbox", "Bool?", "chromiumSandbox"),
    ],
  },
  ContextOptions: {
    doc: "Browser context options. An omitted field is left unset.",
    fields: [
      f("viewport", "Viewport?"),
      f("user_agent", "String?", "userAgent"),
      f("locale", "String?"),
      f("timezone_id", "String?", "timezoneId"),
      f("geolocation", "Geolocation?"),
      f("offline", "Bool?"),
      f("http_credentials", "HttpCredentials?", "httpCredentials"),
      f("ignore_https_errors", "Bool?", "ignoreHTTPSErrors"),
      f("java_script_enabled", "Bool?", "javaScriptEnabled"),
      f("base_url", "String?", "baseURL"),
      f("color_scheme", "ColorScheme?", "colorScheme"),
      f("accept_downloads", "Bool?", "acceptDownloads"),
      f("storage_state", "String?", "storageState"),
      f("permissions", "FixedArray[String]?"),
      f("extra_http_headers", "Map[String, String]?", "extraHTTPHeaders"),
    ],
  },
  PersistentOptions: {
    doc: "Persistent-context launch options. Playwright takes one flat object.",
    fields: [
      f("headless", "Bool?"),
      f("timeout", "Int?"),
      f("slow_mo", "Int?", "slowMo"),
      f("args", "FixedArray[String]?"),
      f("executable_path", "String?", "executablePath"),
      f("channel", "String?"),
      f("viewport", "Viewport?"),
      f("user_agent", "String?", "userAgent"),
      f("locale", "String?"),
      f("timezone_id", "String?", "timezoneId"),
      f("offline", "Bool?"),
      f("color_scheme", "ColorScheme?", "colorScheme"),
    ],
  },
  ConnectOptions: {
    doc: "Options for connecting over the Chrome DevTools Protocol.",
    fields: [f("timeout", "Int?"), f("slow_mo", "Int?", "slowMo")],
  },
  GotoOptions: {
    doc: "Navigation options.",
    fields: [f("timeout", "Int?"), f("wait_until", "WaitUntil?", "waitUntil"), f("referer", "String?")],
  },
  TimeoutOptions: {
    doc: "A timeout override, in milliseconds.",
    fields: [f("timeout", "Int?")],
  },
  MousePressOptions: {
    doc: "Button and click count for mouse down and up.",
    fields: [f("button", "MouseButton?"), f("click_count", "Int?", "clickCount")],
  },
  ClickOptions: {
    doc: "Click options.",
    fields: [
      f("button", "MouseButton?"),
      f("click_count", "Int?", "clickCount"),
      f("delay", "Int?"),
      f("timeout", "Int?"),
      f("force", "Bool?"),
      f("modifiers", "FixedArray[String]?"),
    ],
  },
  FillOptions: {
    doc: "Fill and hover options (`force`, `timeout`).",
    fields: [f("timeout", "Int?"), f("force", "Bool?")],
  },
  TypeOptions: {
    doc: "Typing options.",
    fields: [f("delay", "Int?"), f("timeout", "Int?")],
  },
  PressOptions: {
    doc: "Key-press options.",
    fields: [f("delay", "Int?"), f("timeout", "Int?")],
  },
  CheckOptions: {
    doc: "Checkbox options.",
    fields: [f("force", "Bool?"), f("timeout", "Int?")],
  },
  LocatorWaitOptions: {
    doc: "Locator wait options.",
    fields: [f("state", "LocatorState?"), f("timeout", "Int?")],
  },
  RoleOptions: {
    doc: "ARIA role query options.",
    fields: [f("name", "String?"), f("exact", "Bool?")],
  },
  TextOptions: {
    doc: "Text query options.",
    fields: [f("exact", "Bool?")],
  },
  TracingStartOptions: {
    doc: "Trace start options.",
    fields: [
      f("screenshots", "Bool?"),
      f("snapshots", "Bool?"),
      f("sources", "Bool?"),
      f("title", "String?"),
      f("name", "String?"),
    ],
  },
  TracingStopOptions: {
    doc: "Where to write the trace.",
    fields: [f("path", "String")],
  },
  ClockTimeOptions: {
    doc: "Fake-clock install options.",
    fields: [f("time", "String?")],
  },
  ClipRect: {
    doc: "Screenshot clip rectangle in CSS pixels.",
    fields: [
      f("x", "Double"),
      f("y", "Double"),
      f("width", "Double"),
      f("height", "Double"),
    ],
  },
  ScreenshotOptions: {
    doc: "Screenshot capture options.",
    fields: [
      f("path", "String?"),
      f("kind", "ScreenshotType?", "type"),
      f("full_page", "Bool?", "fullPage"),
      f("clip", "ClipRect?"),
      f("quality", "Int?"),
      f("omit_background", "Bool?", "omitBackground"),
      f("timeout", "Int?"),
    ],
  },
  PdfOptions: {
    doc: "PDF generation options (`Page.pdf`).",
    fields: [
      f("path", "String?"),
      f("format", "String?"),
      f("width", "String?"),
      f("height", "String?"),
      f("landscape", "Bool?"),
      f("print_background", "Bool?", "printBackground"),
      f("scale", "Double?"),
      f("page_ranges", "String?", "pageRanges"),
      f("prefer_css_page_size", "Bool?", "preferCSSPageSize"),
    ],
  },
  Cookie: {
    doc: "Browser cookie record.",
    fields: [
      f("name", "String"),
      f("value", "String"),
      f("url", "String?"),
      f("domain", "String?"),
      f("path", "String?"),
      f("expires", "Double?"),
      f("http_only", "Bool?", "httpOnly"),
      f("secure", "Bool?"),
      f("same_site", "SameSite?", "sameSite"),
      f("partition_key", "String?", "partitionKey"),
    ],
  },
  StorageStateOptions: {
    doc: "Storage state export options (`BrowserContext.storageState`).",
    fields: [f("path", "String?"), f("indexed_db", "Bool?", "indexedDB")],
  },
  WaitForFunctionOptions: {
    doc: "Polling/timeout options for `wait_for_function`.",
    fields: [f("polling", "Int?"), f("timeout", "Int?")],
  },
  RouteFulfillOptions: {
    doc: "Synthetic response options for `Route::fulfill`. `body_bytes` takes precedence over `body` if both are set.",
    fields: [
      f("status", "Int?"),
      f("content_type", "String?", "contentType"),
      f("headers", "Map[String, String]?"),
      f("path", "String?"),
      f("body", "String?"),
      f("body_bytes", "Bytes?", "body"),
    ],
  },
  RouteContinueOptions: {
    doc: "Override options for `Route::continue_` / `Route::fallback`.",
    fields: [
      f("url", "String?"),
      f("http_method", "String?", "method"),
      f("headers", "Map[String, String]?"),
      f("post_data", "String?", "postData"),
      f("post_bytes", "Bytes?", "postData"),
    ],
  },
}
