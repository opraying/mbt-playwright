///|
/// - **Overlay**: builder-values — read cookies and storage state snapshots from `BrowserContext`.

///|
fn opt_str_field(obj : @ffi.Js, key : String) -> String? {
  let raw = @ffi.prop_raw(obj, key)
  if @ffi.is_null(raw) {
    None
  } else {
    Some(raw.cast())
  }
}

///|
fn opt_double_field(obj : @ffi.Js, key : String) -> Double? {
  let raw = @ffi.prop_raw(obj, key)
  if @ffi.is_null(raw) {
    None
  } else {
    Some(@ffi.to_double(raw))
  }
}

///|
fn decode_cookie(raw : @ffi.Js) -> @Model.Cookie {
  let same_site = match opt_str_field(raw, "sameSite") {
    Some(wire) => @Model.SameSite::from_wire(wire)
    None => None
  }
  @Model.Cookie::make(
    @ffi.cookie_req_str(raw, "name"),
    @ffi.cookie_req_str(raw, "value"),
    domain?=opt_str_field(raw, "domain"),
    path?=opt_str_field(raw, "path"),
    expires?=opt_double_field(raw, "expires"),
    http_only=@ffi.prop_bool(raw, "httpOnly"),
    secure=@ffi.prop_bool(raw, "secure"),
    same_site?,
    partition_key?=opt_str_field(raw, "partitionKey"),
  )
}

///|
/// Return cookies for this context, optionally filtered by `urls`.
///
/// - **Upstream**: `playwright-core` `BrowserContext.cookies`
pub fn[R] BrowserContext::cookies(
  self : BrowserContext,
  urls? : FixedArray[String],
) -> @Effect.Effect[Array[@Model.Cookie], @Errors.PlaywrightError, R] {
  let urls_js = match urls {
    Some(xs) => @ffi.js(xs)
    None => @ffi.ffi_undefined()
  }
  let raw : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() {
    @ffi.context_cookies(@ffi.js(self), urls_js)
  })
  raw.map(fn(arr) {
    Array::from_fixed_array(@ffi.js_array_to_fixed(arr).map(decode_cookie))
  })
}

///|
/// Export the context cookies and origins (`localStorage` / optional `IndexedDB`) as JSON text.
///
/// - **Upstream**: `playwright-core` `BrowserContext.storageState`
pub fn[R] BrowserContext::storage_state_json(
  self : BrowserContext,
  options? : @Model.StorageStateOptions,
) -> @Effect.Effect[String, @Errors.PlaywrightError, R] {
  let opts_js = match options {
    Some(o) => encode_storage_state_options(o)
    None => @ffi.ffi_undefined()
  }
  lift(fn() { @ffi.context_storage_state_json(@ffi.js(self), opts_js) })
}
