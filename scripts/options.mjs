// Option structs. `wire` is the Playwright object key when it is not the field name.
// The generator writes Model/options.generated.mbt from this table. MoonBit
// sources do not carry codegen annotations.

const f = (name, type, wire) => ({ name, type, key: wire ?? name })

export const enumTypes = new Set([
  "WaitUntil",
  "ColorScheme",
  "MouseButton",
  "LocatorState",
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
}
