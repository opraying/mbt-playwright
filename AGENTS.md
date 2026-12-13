# playwright (`mbt-playwright`)

Effect-style Playwright for MoonBit (`opraying/playwright`, `js` target) built on `opraying/effect` and npm `playwright-core`. No second runtime and no generated `.ts`/`.js` glue.

## Layout

| Path | Role |
| --- | --- |
| `internal/ffi/ffi.mbt` | Shared module-private `Js` type (never exposed in public signatures) |
| `Errors/` | Pure hand-written `PlaywrightError` suberror and `from_name` |
| `Model/` | Generated option structs (`options.generated.mbt` from `scripts/options.mjs`) + hand-written wire enums |
| `Playwright/` | Handles & methods (`*.generated.mbt` symlinks from `scripts/gen-playwright.mjs`) + hand-written overlays (`layer.mbt`, `executable.mbt`, `cookies.mbt`, `expect.mbt`, `events.mbt`, `playwright.mbt`) |
| `generated/` | `opraying/mbt-generated` submodule (branch `playwright`); `<Pkg>/*.generated.mbt` are tracked relative symlinks |
| `examples/` | `app/` (smoke), `page/` (Headless Chromium page + locator E2E), `fail/` |
| `scripts/` | `playwright-build.sh`, `ci.sh`, `check-tree.sh`, `gen-playwright.mjs`, `surface.mjs`, `options.mjs`, `pack-sdk.sh`, `test-sdk-consumer.sh`, `TRANSLATOR.md` |
| `BUILD.md`, `README.md` | Build/generate cookbook and human introduction |

## Invariants

- **Generated bindings**: Stubs live in the `generated/` submodule (`opraying/mbt-generated`, branch `playwright`) and are linked as tracked `<Pkg>/*.generated.mbt` symlinks. Never edit `*.generated.mbt` by hand; add methods to `scripts/surface.mjs`, regenerate, commit inside `generated/`, and bump the submodule pointer.
- **Handle vs service design**: `Browser` and `BrowserContext` are Effect services; never turn `Page`, `Locator`, `Keyboard`, `Mouse`, or `Request` into services. Keep all handle types in `Playwright/` (methods belong to their type's package).
- **Options, FFI & overlays**: Never pass raw Playwright option objects (use `Model` structs whose encoders omit `None`). `@ffi.Js` never appears in public `*.mbti`. Overlays carry `/// - **Overlay**:` / `/// - **Extension**:` and a test (`check-mbt-idioms.mjs`). Zero stray `.ts`/`.js`/`.mts`/`.cjs` (`check-tree.sh`).
- **Single-process checking & loop bans**: Always run `./scripts/playwright-build.sh check` (one `moon check --deny-warn --target js`). Never loop `for p in ...; moon check "$p"`, never `rm -rf _build` first, and never run `ci.sh` per file save.
- **No machine-local paths or credentials**: Resolve tools via `PATH`, `MOON_HOME`, and `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH`.

## Forced Recipes

| # | Situation | Command (from repo root) | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Regenerate after a surface or options edit | `./scripts/playwright-build.sh generate --with-deps` then `./scripts/playwright-build.sh check` | per-file `moon check` loop |
| R2 | Regenerate all generated files | `./scripts/playwright-build.sh generate` then `./scripts/playwright-build.sh check` | deleting `_build/` first |
| R3 | Whole-module 0-warning check after `.mbt` edit | `./scripts/playwright-build.sh check` | per-package `moon check` loop |
| R4 | Runtime tests (debug and release) | `./scripts/playwright-build.sh test` / `./scripts/playwright-build.sh test --release` | — |
| R5 | Tree and idiom gate | `./scripts/check-tree.sh` and `node scripts/check-mbt-idioms.mjs` | skipping `--check` |
| R6 | Full CI gate (**once** at end) | `./scripts/ci.sh` | running `ci.sh` per save |
| R7 | Consumer SDK tarball & workspace consumer smoke | `./scripts/playwright-build.sh pack --check` and `./scripts/test-sdk-consumer.sh` | packing without `--check` |
| R14 | Force regeneration | `./scripts/playwright-build.sh generate --force` | `rm -rf _build` |
| R15 | Refresh the Playwright surface | `./scripts/playwright-build.sh generate` | editing `*.generated.mbt` by hand |

## Guardrails

- **Write-if-changed**: `gen-playwright.mjs` writes `generated/<Pkg>/*.generated.mbt` only when formatted content differs and preserves symlinks so warm `moon check` stays incremental.
- **moonfmt is canonical**: `playwright-build.sh generate` ends with `scripts/check-fmt.sh write`, so `generated/**/*.generated.mbt` and every `moon.pkg` it rewrites are moonfmt output; `check-fmt.sh` (CI step 2b) checks them too.
- **Surface-driven generation**: `scripts/surface.mjs` is the method list — add a row there instead of a hand-written wrapper.
- **Regression check**: After modifying build or generator scripts, run `../../mbt-platforms/verify-script-ux.sh` and `../../mbt-platforms/bench-platforms.py --only playwright`.

## Workspace, Temp Artifacts & Release

- **Shared external workspace (`mbt-workspace`)**: Develop, check, and test this repo as a member of the shared external workspace (`source "$HOME/.cache/mbt/workspaces/core/env.sh"`, initialized via `mbt-workspace ws init`) so all 32 `opraying/*` modules and consumers share one external `_build/` + `ccache`. Do not create or commit in-repo `_build/`, `.mooncakes/`, or `moon.work` (`mbt-workspace ws hygiene` enforces zero in-repo build artifacts); committed `moon.mod` keeps registry version pins only (never `path =` or machine-local paths).
- **Project-local temp & verification artifacts (`scratchpad/`)**: Place all agent-generated temporary files, verification logs, screenshots, recordings, and one-off scripts inside this repo's gitignored & `.moonignore`d `scratchpad/` directory — **never** write to `/tmp`, `$TMPDIR`, or `$HOME`. Never import from or commit `scratchpad/`.
- **Zero-bump daily dev & milestone releases**: Do **not** manually bump `version` in `moon.mod`, edit `pub fn version()`, tag `v*`, or run `moon publish` after edits. Use Conventional Commits (`feat:`, `fix:`, `feat!:` / `BREAKING CHANGE:` for public API removals or signature changes, `docs:`/`test:`/`chore:` for non-release commits) and keep `pkg.generated.mbti` synced (`moon info`). Versioning (`0.x`: breaking → minor, feat/fix → patch), `CHANGELOG.md`, downstream `moon work sync` pins, isolated `MOON_WORK=off` registry gate + `ci package-audit`, consumer acceptance (`holt`, `verx-studio`, `design-studio`), and publishing are automated at milestones via `mbt-workspace` (`milestone plan` → `milestone run` → `milestone remote`; see `mbt-workspace/RELEASE_FLOW.md`).
