# Translator

`scripts/gen-playwright.mjs` reads `scripts/surface.mjs` and `scripts/options.mjs`. Playwright object keys live in that table, not in MoonBit comments. Parameters are structs. `chromium` / `firefox` / `webkit` are values, so the binding loads `playwright-core` with `createRequire` from `node:module`. That runs under Node and under Bun (`MOON_NODE_OVERRIDE`). `moon build` output stays an ES module.

No generator writes `.ts` or `.js`.

## What is emitted

| Input | Output |
| --- | --- |
| `surface.mjs` `handles` | `#external` types in `Playwright/types.generated.mbt` |
| `surface.mjs` methods | `Playwright/<module>.generated.mbt` |
| `Model` structs | private `encode_*` in `Playwright/encode.generated.mbt` plus a JS object builder that omits `None` |
| `scopeOf` | `acquire_release` that calls `close` when the scope ends |
| `Model` structs | `Model/builders.generated.mbt` `Type::make` with optional fields |

Async methods return `Effect[A, PlaywrightError, R]`. The promise is `Effect.tryPromise`; the rejection's `name` / `message` go through `PlaywrightError::from_name`. Sync methods that cannot fail return the value directly.

## Services

Only `Browser` and `BrowserContext` (`Playwright/layer.mbt`). `Browser::layer` / `BrowserContext::layer` use `Layer::scoped`, which is `Layer.effect` (the layer owns the `Scope`).

## Can

- `chromium` / `firefox` / `webkit` via `createRequire(...)("playwright-core")`. `#module` would call the value. The same loader works in Moon's CommonJS test file and in the ESM bundle.
- Instance methods and getters.
- Optional struct, enum, string, bool, int, and double arguments.
- Nullable handles and strings (`None` when JavaScript returns `null`).
- `Page.evaluate` as `evaluate_json` (JSON text).

## Not yet

| Gap | Why |
| --- | --- |
| `route` / `unroute` | The handler is a callback into MoonBit. It wants its own overlay, not another generated method. |
| Event streams | One-shot `wait_for_dialog` / `wait_for_download` / `wait_for_popup` are generated. A `Stream` of requests is not. |
| `Browser.contexts` / `BrowserContext.pages` | Returning `Array` is banned on the public surface. A `FixedArray` conversion is a follow-up. |
| HAR, coverage, video, PDF, screencast | Not in `surface.mjs`. |
| `cloakbrowser` | Optional peer of the reference package. Not a dependency here. |
| Every Playwright overload | The surface is the supported set. Add a row to `surface.mjs` and regenerate. |

## ABI

`extern "js"` parameters are primitives, `#external` handles, `FixedArray`, or `@ffi.Js`. They are not `T?`, `Array`, or `Result`. `@ffi.Js` stays in private functions and `internal/ffi`.
