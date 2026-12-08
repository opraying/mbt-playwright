#!/usr/bin/env bash
# Main gate. Run once at the end of a change, not in a save loop.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# opraying/* dependencies resolve from the self-hosted local registry when it
# is checked out beside this repo (same layout as the other mbt-* repos).
registry_env="$(cd ../.. && pwd)/mbt-platforms/local-registry/env.sh"
if [[ -z "${MOON_HOME:-}" && -f "${registry_env}" ]]; then
  # shellcheck source=/dev/null
  source "${registry_env}"
fi

export PATH="${HOME}/.moon/bin:${PATH}"

echo "==> 0. npm side (playwright-core, effect)"
[[ -d node_modules/playwright-core && -d node_modules/effect ]] || ./scripts/playwright-build.sh setup

echo "==> 1. generate (write-if-changed)"
./scripts/playwright-build.sh generate

echo "==> 2. MoonBit idiom ratchet"
node scripts/check-mbt-idioms.mjs

echo "==> 2b. moonfmt (tracked MoonBit sources)"
./scripts/check-fmt.sh

echo "==> 3. tree integrity"
./scripts/check-tree.sh

echo "==> 4. whole-module 0-warning check (one moon process)"
./scripts/playwright-build.sh check

echo "==> 5. package tests"
./scripts/playwright-build.sh test

echo "==> 6. examples/app"
./scripts/playwright-build.sh example

echo "==> 7. no TypeScript or JavaScript is generated into the repository"
if [[ -d .git ]]; then
  stray="$(git ls-files --cached --others --exclude-standard -- '*.ts' '*.js' '*.mts' '*.cjs' | while read -r f; do [[ -e "$f" ]] && echo "$f"; done || true)"
  if [[ -n "${stray}" ]]; then
    echo "unexpected TypeScript / JavaScript sources:" >&2
    echo "${stray}" >&2
    exit 1
  fi
fi

cc_script="$(cd ../.. && pwd)/mbt-platforms/scripts/check-callability.mjs"
if [[ -f "$cc_script" ]]; then
  echo "==> 8. .mbti API callability ratchet ($cc_script)"
  node "$cc_script" --repo mbt-playwright
elif [[ "${SKIP_CALLABILITY:-0}" != "1" ]]; then
  echo "FAIL: check-callability.mjs not found at $cc_script (set SKIP_CALLABILITY=1 to bypass)" >&2
  exit 1
fi

echo "==> ci: ok"
