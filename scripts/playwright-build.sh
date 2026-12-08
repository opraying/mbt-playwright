#!/usr/bin/env bash
# Unified generate, check, test, build, run, example, and pack CLI for mbt-playwright.
#
# Usage:
#   ./scripts/playwright-build.sh setup
#   ./scripts/playwright-build.sh generate [--with-deps] [-j N|--jobs N] [--force] [--check]
#   ./scripts/playwright-build.sh check [Pkg ...]
#   ./scripts/playwright-build.sh test [moon test args...]
#   ./scripts/playwright-build.sh build <path> [args...]
#   ./scripts/playwright-build.sh run <path> [-- args...]
#   ./scripts/playwright-build.sh pack [--generate] [--check] [-j N]
#   ./scripts/playwright-build.sh example
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

export PATH="${HOME}/.moon/bin:${PATH}"
TARGET="${MOON_TARGET:-js}"
# Moon runs JS tests and `moon run` with this program. `bun` is a valid value.
JS_RUN="${MOON_NODE_OVERRIDE:-node}"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/playwright-build.sh <command> [args...]

Core commands:
  generate [--with-deps] [-j N|--jobs N] [--force] [--check]
                           Run gen-playwright (write-if-changed).
  check [Pkg ...]          Run ONE `moon check --deny-warn --target js`.
  test [args...]           Run `moon test --target js` (Node, playwright-core + effect).
  build <path> [args...]   Run `moon build <path> --target js`.
  run <path> [-- args...]  Run `moon run <path> --target js`.
  pack [--generate] [--check] [-j N]
                           Stage a consumer SDK tarball under _release/.

Other commands:
  setup                    Install playwright-core and effect (npm or bun).
  generated [--check]      Alias for generate.
  example                  Run examples/app and examples/page and compare stdout with expected.txt.
  publish-check            Tree check, generated freshness, 0-warning check, pack --check.

JS tests and example programs run with MOON_NODE_OVERRIDE when it is set
(for example \`bun\`). Otherwise they run with \`node\`.
EOF
}

need_npm() {
  if [[ ! -d node_modules/playwright-core || ! -d node_modules/effect ]]; then
    echo "node_modules is missing: run ./scripts/playwright-build.sh setup" >&2
    exit 1
  fi
}

run_generate() {
  need_npm
  local check_flag=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --check) check_flag=(--check); shift ;;
      --with-deps|--force) shift ;;
      -h|--help) usage; exit 0 ;;
      -j|--jobs)
        if [[ $# -lt 2 || ! "$2" =~ ^[1-9][0-9]*$ ]]; then
          echo "error: $1 requires a positive integer" >&2
          exit 1
        fi
        shift 2
        ;;
      -j*)
        local jval="${1#-j}"
        if [[ ! "${jval}" =~ ^[1-9][0-9]*$ ]]; then
          echo "error: -j requires a positive integer" >&2
          exit 1
        fi
        shift
        ;;
      --jobs=*)
        local jval="${1#--jobs=}"
        if [[ ! "${jval}" =~ ^[1-9][0-9]*$ ]]; then
          echo "error: --jobs requires a positive integer" >&2
          exit 1
        fi
        shift
        ;;
      --*)
        echo "error: unknown flag for generate: $1" >&2
        exit 1
        ;;
      *)
        echo "error: generate takes flags, not package names ($1)" >&2
        exit 1
        ;;
    esac
  done
  node scripts/gen-playwright.mjs ${check_flag[@]+"${check_flag[@]}"}
  if [[ ${#check_flag[@]} -eq 0 ]]; then
    # moon is layout-sensitive: the formatter's output is the canonical form.
    # Normalise everything the generator wrote (moon.pkg files and
    # generated/**/*.generated.mbt) with moonfmt.
    ./scripts/check-fmt.sh write >/dev/null
  fi
}

cmd="${1:-}"
if [[ -z "${cmd}" || "${cmd}" == "-h" || "${cmd}" == "--help" ]]; then
  usage
  exit 0
fi
shift

case "${cmd}" in
  setup)
    if command -v bun >/dev/null 2>&1; then
      bun install --ignore-scripts
    elif command -v npm >/dev/null 2>&1; then
      npm install --ignore-scripts --no-audit --no-fund
    else
      echo "error: neither bun nor npm is on PATH" >&2
      exit 1
    fi
    ;;
  generate|generated)
    run_generate "$@"
    ;;
  check)
    pkgs=()
    for a in "$@"; do
      case "$a" in
        -h|--help) usage; exit 0 ;;
        *) pkgs+=("$a") ;;
      esac
    done
    if [[ ${#pkgs[@]} -eq 0 ]]; then
      moon check --deny-warn --target "${TARGET}" Errors Model Playwright internal/ffi examples/app examples/page
    else
      moon check --deny-warn --target "${TARGET}" "${pkgs[@]}"
    fi
    ;;
  test)
    need_npm
    moon test --target "${TARGET}" "$@"
    ;;
  build)
    if [[ $# -eq 0 || "$1" == "-h" || "$1" == "--help" ]]; then
      echo "error: build requires <path>" >&2
      exit 1
    fi
    moon build "$@" --target "${TARGET}"
    ;;
  run)
    if [[ $# -eq 0 || "$1" == "-h" || "$1" == "--help" ]]; then
      echo "error: run requires <path>" >&2
      exit 1
    fi
    moon run "$@" --target "${TARGET}"
    ;;
  example)
    need_npm
    moon build examples/app --target "${TARGET}" --release
    "${JS_RUN}" _build/js/release/build/examples/app/app.js | diff -u examples/app/expected.txt -
    echo "example: examples/app prints examples/app/expected.txt"
    moon build examples/page --target "${TARGET}" --release
    "${JS_RUN}" _build/js/release/build/examples/page/page.js | diff -u examples/page/expected.txt -
    echo "example: examples/page prints examples/page/expected.txt"
    ;;
  pack)
    ./scripts/pack-sdk.sh "$@"
    ;;
  fmt)
    ./scripts/check-fmt.sh write
    ;;
  fmt-check)
    ./scripts/check-fmt.sh check
    ;;
  publish-check)
    ./scripts/check-tree.sh
    ./scripts/playwright-build.sh generate --check
    ./scripts/playwright-build.sh check
    ./scripts/pack-sdk.sh --check
    ;;
  *)
    echo "error: unknown command: ${cmd}" >&2
    usage >&2
    exit 1
    ;;
esac
