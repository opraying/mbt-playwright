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
