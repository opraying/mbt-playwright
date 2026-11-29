///|
/// - **Overlay**: c-procedural — locate a local Chromium or Chrome executable for `LaunchOptions::executable_path`.

///|
fn is_valid_browser_binary(path : String) -> Bool {
  if !@ffi.path_is_executable(path) {
    return false
  }
  match path.find(".app/Contents/MacOS/") {
    Some(idx) => {
      let contents_dir = path[:idx].to_owned() + ".app/Contents/Frameworks"
      @ffi.path_is_dir(contents_dir)
    }
    None => true
  }
}

///|
fn parse_chromium_revision(name : String) -> Int32 {
  let mut idx = name.length() - 1
  let mut digits = 0
  let mut rev = 0
  let mut mult = 1
  while idx >= 0 {
    let ch = name[idx].to_int()
    if ch >= 48 && ch <= 57 {
      rev = rev + (ch - 48) * mult
      mult = mult * 10
      digits += 1
      idx -= 1
    } else {
      break
    }
  }
  if digits > 0 {
    rev
  } else {
    0
  }
}

///|
fn probe_ms_playwright_dir(base : String, rels : Array[String]) -> String? {
  if !@ffi.path_is_dir(base) {
    return None
  }
  let entries = @ffi.read_dir_entries(base)
  let cands : Array[(Int32, String)] = []
  for name in entries {
    if name.has_prefix("chromium") {
      cands.push((parse_chromium_revision(name), name))
    }
  }
  cands.sort_by(fn(a, b) {
    if b.0 != a.0 {
      b.0.compare(a.0)
    } else {
      b.1.compare(a.1)
    }
  })
  for cand_entry in cands {
    let root = base + "/" + cand_entry.1
    for rel in rels {
      let cand = root + "/" + rel
      if is_valid_browser_binary(cand) {
        return Some(cand)
      }
    }
  }
  None
}

///|
/// Locate a usable Chromium/Chrome executable (`PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH`,
/// Playwright browser caches, or system Chrome/Chromium).
/// When `headless` is `false`, `chrome-headless-shell` binaries are skipped.
///
/// - **Extension**: browser discovery helper in `opraying/playwright/Playwright`.
pub fn find_chromium_executable(headless~ : Bool = true) -> String? {
  let env_raw = @ffi.env_var("PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH")
  if !@ffi.is_null(env_raw) {
    let env_path : String = env_raw.cast()
    if is_valid_browser_binary(env_path) {
      return Some(env_path)
    }
  }
  let home = @ffi.home_dir()
  if home.length() > 0 {
    let mac_cache = home + "/Library/Caches/ms-playwright"
    let mac_rels : Array[String] = [
      "chrome-mac-arm64/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing",
      "chrome-mac/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing",
      "chrome-mac-arm64/Chromium.app/Contents/MacOS/Chromium", "chrome-mac/Chromium.app/Contents/MacOS/Chromium",
    ]
    if headless {
      mac_rels.push("chrome-headless-shell-mac-arm64/chrome-headless-shell")
      mac_rels.push("chrome-headless-shell-mac/chrome-headless-shell")
    }
    match probe_ms_playwright_dir(mac_cache, mac_rels) {
      Some(found) => return Some(found)
      None => ()
    }
    let linux_cache = home + "/.cache/ms-playwright"
    let linux_rels : Array[String] = [
      "chrome-linux64/chrome", "chrome-linux/chrome",
    ]
    if headless {
      linux_rels.push("chrome-headless-shell-linux64/chrome-headless-shell")
    }
    match probe_ms_playwright_dir(linux_cache, linux_rels) {
      Some(found) => return Some(found)
      None => ()
    }
  }
  let system_candidates : FixedArray[String] = [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/usr/bin/google-chrome", "/usr/bin/chromium", "/usr/bin/chromium-browser",
  ]
  for cand in system_candidates {
    if is_valid_browser_binary(cand) {
      return Some(cand)
    }
  }
  None
}
