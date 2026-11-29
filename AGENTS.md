# playwright (`mbt-playwright`)

Effect-style Playwright for MoonBit: `opraying/playwright@0.3.0`, built on `opraying/effect@0.4.4`. MoonBit compiles **to JS** and calls npm `playwright-core` (paired with `effect@4.1.7`). There is no second runtime and no generated `.ts`/`.js` glue.

Sibling conventions follow `mbt-effect` / `mbt-agent`.

## Layout

| Path | Role |
| --- | --- |
| `internal/ffi/ffi.mbt` | Shared `Js` value. Public signatures never mention it |
| `Errors/` | `PlaywrightError` suberror and `from_name` |
| `Model/` | Option structs from `scripts/options.mjs`, plus hand-written enums whose `wire` method is the Playwright string |
| `Playwright/` | Handles and methods (`*.generated.mbt` from `scripts/gen-playwright.mjs`) plus overlays (`layer.mbt`, `executable.mbt`, `cookies.mbt`, `expect.mbt`, `route.mbt`, `events.mbt`) |
| `examples/` | `app/` (prints `chromium`), `page/` (Headless Chromium page + locator E2E), `fail/` |
| `scripts/` | `playwright-build.sh`, `ci.sh`, `check-tree.sh`, `pack-sdk.sh`, `test-sdk-consumer.sh`, `new-app.sh`, `gen-playwright.mjs`, `surface.mjs`, `options.mjs`, `TRANSLATOR.md` |

## Invariants

- **Do not make Page, Locator, Keyboard, Mouse, or Request an Effect service.** A program has many of them. `Browser` and `BrowserContext` are the services.
- **Do not pass raw Playwright option objects.** Options are `Model` structs. Encoders omit `None`.
- **Do not split the handle types across MoonBit packages.** Methods are defined in the package that owns the type, and the types refer to each other.
- **No generated TypeScript or JavaScript.** `check-tree.sh` fails on stray `.ts`/`.js`/`.mts`/`.cjs`.
- **Generated bindings are not tracked.** `**/*.generated.mbt` is git-ignored; `ci.sh` regenerates them and `.moonignore` ships them.
- **`@ffi.Js` never appears in a public `*.mbti`.**
- **Hand-written overlays** carry `/// - **Overlay**:` or `/// - **Extension**:` and a test (`node scripts/check-mbt-idioms.mjs`).
- **Single-process checking.** `playwright-build.sh check` is one `moon check --deny-warn --target js`.
- **No machine-local paths.** Tools come from `PATH` and `MOON_HOME`.

## Forced recipes

| # | Situation | Command (from repo root) | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Regenerate after a surface or schema edit | `./scripts/playwright-build.sh generate --with-deps` then `./scripts/playwright-build.sh check` | a per-file `moon check` loop |
| R2 | Regenerate all generated files | `./scripts/playwright-build.sh generate` then `./scripts/playwright-build.sh check` | deleting `_build/` first |
| R3 | Whole-module 0-warning check after any `.mbt` edit | `./scripts/playwright-build.sh check` | per-package `moon check` loop |
| R4 | Runtime tests (debug and release) | `./scripts/playwright-build.sh test` / `./scripts/playwright-build.sh test --release` | — |
| R5 | Tree and idiom gate | `./scripts/check-tree.sh` and `node scripts/check-mbt-idioms.mjs` | skipping `--check` |
| R6 | Full CI gate (**once** at the end) | `./scripts/ci.sh` | running `ci.sh` per file save |
| R7 | Consumer SDK tarball and workspace consumer smoke | `./scripts/playwright-build.sh pack --check` and `./scripts/test-sdk-consumer.sh` | packing without `--check` |
| R14 | Force regeneration | `./scripts/playwright-build.sh generate --force` | `rm -rf _build` |
| R15 | Refresh the Playwright surface | `./scripts/playwright-build.sh generate` | editing `*.generated.mbt` by hand |

## Emitter and performance guardrails

- **Write-if-changed**: `gen-playwright.mjs` skips unchanged writes so warm `moon check` stays incremental.
- **Surface, not a dump of every overload.** `scripts/surface.mjs` is the method list. Add a row there instead of a handwritten wrapper.
- **Regression check**: After modifying build or generator scripts, run the coordinator `verify-script-ux.sh` and `bench-platforms.py`.
