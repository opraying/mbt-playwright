///|
/// Untyped JavaScript value. Never part of a public signature of the module.
#external
pub type Js

///|
/// - **Extension**: MoonBit JS FFI identity in `opraying/playwright/internal/ffi`.
pub fn[A] js(a : A) -> Js = "%identity"

///|
/// - **Extension**: MoonBit JS FFI identity in `opraying/playwright/internal/ffi`.
pub fn[A] Js::cast(value : Js) -> A = "%identity"

///|
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn ffi_undefined() -> Js =
  #| () => undefined

///|
extern "js" fn ffi_is_null_raw(value : Js) -> Bool =
  #| (value) => value == null || value === undefined

///|
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub fn is_null(value : Js) -> Bool {
  ffi_is_null_raw(value)
}

///|
/// Copy a JavaScript `Uint8Array` or `Buffer` into an immutable MoonBit `Bytes`.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn bytes_from_js(value : Js) -> Bytes =
  #| (v) => v instanceof Uint8Array ? new Uint8Array(v) : new Uint8Array(0)

///|
/// Wrap MoonBit `Bytes` as a Node `Buffer` for `playwright-core`.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn bytes_to_buffer(bytes : Bytes) -> Js =
  #| (b) => Buffer.from(b)

///|
/// Convert a JavaScript `Array` value into a `FixedArray[Js]`.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn js_array_to_fixed(value : Js) -> FixedArray[Js] =
  #| (v) => Array.isArray(v) ? Array.from(v) : []

///|
extern "js" fn ffi_pairs_to_js_obj(
  keys : FixedArray[String],
  vals : FixedArray[String],
) -> Js =
  #| (keys, vals) => {
  #|   const o = {};
  #|   for (let i = 0; i < keys.length; i++) o[keys[i]] = vals[i];
  #|   return o;
  #| }

///|
extern "js" fn ffi_js_obj_keys(obj : Js) -> FixedArray[String] =
  #| (obj) => obj && typeof obj === "object" ? Object.keys(obj) : []

///|
extern "js" fn ffi_js_obj_get_str(obj : Js, key : String) -> String =
  #| (obj, key) => obj && obj[key] != null ? String(obj[key]) : ""

///|
/// Convert `Map[String, String]` to a plain JavaScript object.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub fn string_map_to_js(m : Map[String, String]) -> Js {
  let keys : Array[String] = []
  let vals : Array[String] = []
  for k, v in m {
    keys.push(k)
    vals.push(v)
  }
  ffi_pairs_to_js_obj(
    FixedArray::from_array(keys),
    FixedArray::from_array(vals),
  )
}

///|
/// Read a plain JavaScript string-valued record into `Map[String, String]`.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub fn js_to_string_map(obj : Js) -> Map[String, String] {
  let out : Map[String, String] = Map([])
  for k in ffi_js_obj_keys(obj) {
    out[k] = ffi_js_obj_get_str(obj, k)
  }
  out
}

///|
/// List cookies from a `BrowserContext` (internal bridge).
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn context_cookies(ctx : Js, urls : Js) -> Js =
  #| (ctx, urls) => urls === undefined ? ctx.cookies() : ctx.cookies(urls)

///|
/// Capture storage state JSON text from a `BrowserContext` (internal bridge).
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn context_storage_state_json(ctx : Js, opts : Js) -> Js =
  #| (ctx, opts) => (opts === undefined ? ctx.storageState() : ctx.storageState(opts)).then((s) => JSON.stringify(s))

///|
/// Read a required string field from a Playwright cookie object.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn cookie_req_str(obj : Js, key : String) -> String =
  #| (o, k) => o && o[k] != null ? String(o[k]) : ""

///|
/// Read an optional property from a JS object (`undefined` if null/missing).
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn prop_raw(obj : Js, key : String) -> Js =
  #| (o, k) => (o && o[k] !== undefined && o[k] !== null) ? o[k] : undefined

///|
/// Read a boolean field from a JS object (`false` if missing).
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn prop_bool(obj : Js, key : String) -> Bool =
  #| (o, k) => Boolean(o && o[k])

///|
/// Convert a finite JS number into `Double`.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn to_double(v : Js) -> Double =
  #| (v) => Number(v)

///|
/// Register a Playwright route handler returning a promise for the token callback.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_add(
  target : Js,
  pattern : String,
  handler : (Js) -> Js,
) -> Js =
  #| (t, p, h) => t.route(p, h).then(() => h)

///|
/// Unregister a previously registered Playwright route handler.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_remove(
  target : Js,
  pattern : String,
  handler : Js,
) -> Js =
  #| (t, p, h) => t.unroute(p, h)

///|
/// Abort a routed request.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_abort(route : Js, error_code : Js) -> Js =
  #| (r, c) => c === undefined ? r.abort() : r.abort(c)

///|
/// Continue a routed request.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_continue(route : Js, opts : Js) -> Js =
  #| (r, o) => o === undefined ? r.continue() : r.continue(o)

///|
/// Fall back a routed request to the next matching handler.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_fallback(route : Js, opts : Js) -> Js =
  #| (r, o) => o === undefined ? r.fallback() : r.fallback(o)

///|
/// Fulfill a routed request with a synthetic response.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_fulfill(route : Js, opts : Js) -> Js =
  #| (r, o) => o === undefined ? r.fulfill() : r.fulfill(o)

///|
/// Attach an event listener onto a Playwright emitter and return the token callback.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn event_on(
  target : Js,
  event_name : String,
  cb : (Js) -> Unit,
) -> Js =
  #| (t, ev, cb) => { t.on(ev, cb); return cb; }

///|
/// Remove an event listener previously attached via `event_on`.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn event_off(
  target : Js,
  event_name : String,
  token : Js,
) -> Unit =
  #| (t, ev, cb) => { t.off(ev, cb); }

///|
/// Read an environment variable if non-empty.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn env_var(name : String) -> Js =
  #| (name) => (typeof process !== "undefined" && process.env && process.env[name]) ? process.env[name] : undefined

///|
/// Return the user's home directory, or `""` if unavailable.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn home_dir() -> String =
  #| () => (typeof process !== "undefined" && process.env && (process.env.HOME || process.env.USERPROFILE)) || ""

///|
/// Test whether `path` exists as a directory.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn path_is_dir(path : String) -> Bool =
  #| (p) => {
  #|   const fs = typeof process !== "undefined" && process.getBuiltinModule ? process.getBuiltinModule("node:fs") : null;
  #|   try { return Boolean(fs && fs.statSync(p).isDirectory()); } catch { return false; }
  #| }

///|
/// Test whether `path` is an executable regular file.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn path_is_executable(path : String) -> Bool =
  #| (p) => {
  #|   const fs = typeof process !== "undefined" && process.getBuiltinModule ? process.getBuiltinModule("node:fs") : null;
  #|   if (!fs) return false;
  #|   try {
  #|     if (!fs.statSync(p).isFile()) return false;
  #|     fs.accessSync(p, fs.constants.X_OK);
  #|     return true;
  #|   } catch { return false; }
  #| }

///|
/// List child entry names of directory `path` (empty array on error).
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn read_dir_entries(path : String) -> FixedArray[String] =
  #| (p) => {
  #|   const fs = typeof process !== "undefined" && process.getBuiltinModule ? process.getBuiltinModule("node:fs") : null;
  #|   try { return fs ? fs.readdirSync(p).sort() : []; } catch { return []; }
  #| }

///|
/// Extract an error `name` from a JS `Error` or thrown value.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn error_name(err : Js) -> String =
  #| (e) => (e && typeof e.name === "string" && e.name.length > 0) ? e.name : "Error"

///|
/// Return the current epoch wall-clock time in milliseconds.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn now_ms() -> Double =
  #| () => Date.now()

///|
/// Execute a route handler promise without leaving unhandled Node rejections;
/// on failure, invoke `on_error` and best-effort abort the route.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn route_safe_promise(
  route : Js,
  run_handler : () -> Js,
  on_error : (Js) -> Unit,
) -> Js =
  #| (route, runHandler, onError) => Promise.resolve()
  #|   .then(() => runHandler())
  #|   .catch((err) => {
  #|     try { onError(err); } catch {}
  #|     try { if (route && typeof route.abort === "function") return route.abort().catch(() => {}); } catch {}
  #|   })

///|
/// Extract a message string from a JS `Error` or thrown value.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn error_message(err : Js) -> String =
  #| (e) => (e && typeof e.message === "string" && e.message.length > 0) ? e.message : String(e)

///|
/// Log a warning when a `route_scoped` handler fails without a custom `on_error` callback.
///
/// - **Extension**: MoonBit JS FFI helper in `opraying/playwright/internal/ffi`.
pub extern "js" fn warn_route_error(msg : String) -> Unit =
  #| (msg) => { try { console.warn("[opraying/playwright] route_scoped handler error:", msg); } catch {} }
