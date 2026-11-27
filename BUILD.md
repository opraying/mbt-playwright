# Build

MoonBit `v0.10.22` (`moon` on `PATH`), Node, and npm `playwright-core` / `effect`. The module depends on `opraying/effect@0.3.13` from the registry (`MOON_HOME`).

```bash
./scripts/playwright-build.sh setup
./scripts/playwright-build.sh generate
./scripts/playwright-build.sh check
./scripts/playwright-build.sh test
./scripts/playwright-build.sh example
```

`setup` installs npm dependencies and does not download a browser. A program that calls `launch` needs a browser installed separately.

Moon runs the JS test file and `moon run` with `node`. Set `MOON_NODE_OVERRIDE` to another program, such as `bun`, and the same artifacts run there. `./scripts/playwright-build.sh example` follows that variable.

## Recipes

| # | Situation | Command | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Regenerate after a surface or schema edit | `./scripts/playwright-build.sh generate --with-deps` then `check` | a per-file check loop |
| R2 | Regenerate everything | `./scripts/playwright-build.sh generate` then `check` | deleting `_build/` first |
| R3 | 0-warning check | `./scripts/playwright-build.sh check` | per-package `moon check` |
| R4 | Tests | `./scripts/playwright-build.sh test` and `test --release` | — |
| R5 | Tree and idioms | `./scripts/check-tree.sh` and `node scripts/check-mbt-idioms.mjs` | — |
| R6 | Full gate, once | `./scripts/ci.sh` | `ci.sh` on every save |
| R7 | SDK tarball and consumer | `./scripts/playwright-build.sh pack --check` and `./scripts/test-sdk-consumer.sh` | pack without `--check` |
| R14 | Force regeneration | `./scripts/playwright-build.sh generate --force` | `rm -rf _build` |
| R15 | Schema or service derive only | `./scripts/playwright-build.sh gen-schema <dir>` / `gen-service <dir>` | hand-editing `*.generated.mbt` |

`generate --check` exits non-zero when a generated file would change.
