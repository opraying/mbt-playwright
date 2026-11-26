#!/usr/bin/env bash
# Unpack a packed SDK and check a consumer that calls chromium().name().
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

export PATH="${HOME}/.moon/bin:${PATH}"
ROOT="$(pwd)"
if [[ ! -d "${ROOT}/node_modules/playwright-core" || ! -d "${ROOT}/node_modules/effect" ]]; then
  echo "error: npm dependencies are missing: run ./scripts/playwright-build.sh setup" >&2
  exit 1
fi

VERSION="$(sed -n 's/^version *= *"\([^"]*\)".*/\1/p' moon.mod | head -1)"
if [[ -z "${VERSION}" ]]; then
  echo "error: could not parse version from moon.mod" >&2
  exit 1
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/playwright-sdk-consumer.XXXXXX")"
trap 'rm -rf "${WORK}"' EXIT

mkdir -p _release
TARBALL="${ROOT}/_release/playwright-${VERSION}.tar.gz"
if [[ "${PLAYWRIGHT_SDK_REUSE:-0}" != 1 || ! -f "${TARBALL}" ]]; then
  ./scripts/pack-sdk.sh
fi

SDK="playwright-${VERSION}"
tar -xzf "${TARBALL}" -C "${WORK}"

for excluded in examples tests scripts node_modules bun.lock flake.nix package.json tsconfig.json; do
  if [[ -e "${WORK}/${SDK}/${excluded}" ]]; then
    echo "error: packed SDK contains excluded path '${excluded}'" >&2
    exit 1
  fi
done

DEMO="${WORK}/hello-app"
mkdir -p "${DEMO}"
ln -s "${ROOT}/node_modules" "${WORK}/node_modules"
ln -s "${ROOT}/node_modules" "${DEMO}/node_modules"
printf '%s\n' '{ "private": true }' > "${WORK}/package.json"
printf '%s\n' '{ "private": true }' > "${DEMO}/package.json"

cat > "${WORK}/moon.work" <<EOF
members = [
  "${SDK}",
  "hello-app",
]
EOF

EFFECT_SPEC="$(sed -n 's/.*"\(opraying\/effect@[^"]*\)".*/\1/p' "${WORK}/${SDK}/moon.mod" | head -1)"
if [[ -z "${EFFECT_SPEC}" ]]; then
  echo "error: packed SDK moon.mod does not import opraying/effect" >&2
  exit 1
fi

cat > "${DEMO}/moon.mod" <<EOF
name = "demo/hello-app"
version = "0.1.0"
import {
  "opraying/playwright@${VERSION}",
  "${EFFECT_SPEC}",
}
preferred_target = "js"
supported_targets = "js"
EOF

cat > "${DEMO}/moon.pkg" <<'EOF'
import {
  "opraying/playwright/Playwright",
}

pkgtype(kind: "executable")

supported_targets = "js"
EOF

cat > "${DEMO}/main.mbt" <<'EOF'
///|
fn main {
  println(@Playwright.chromium().name())
}
EOF

(
  cd "${DEMO}"
  moon check . --target js --deny-warn
  moon build . --target js --release
)

OUT_JS="$(find "${WORK}" -path '*/release/build/*' -name 'hello-app.js' | head -1)"
if [[ -z "${OUT_JS}" || ! -f "${OUT_JS}" ]]; then
  echo "error: built JS artifact not found under ${WORK}" >&2
  exit 1
fi
ACTUAL="$("${MOON_NODE_OVERRIDE:-node}" "${OUT_JS}")"
EXPECTED="chromium"
if [[ "${ACTUAL}" != "${EXPECTED}" ]]; then
  echo "error: output mismatch: ${ACTUAL}" >&2
  exit 1
fi
echo "playwright sdk consumer: ok"
