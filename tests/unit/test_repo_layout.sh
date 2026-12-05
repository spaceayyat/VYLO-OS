#!/usr/bin/env bash
# Unit test: repository layout, script hygiene, and honesty of the docs.
# Needs only bash and grep. Usage: tests/unit/test_repo_layout.sh
# ok() and bad() always succeed, so "test && ok || bad" is safe here.
# shellcheck disable=SC2015
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
pass=0; failed=0
ok()   { printf '  PASS  %s\n' "$1"; pass=$((pass + 1)); }
bad()  { printf '  FAIL  %s\n' "$1"; failed=$((failed + 1)); }

for f in README.md LICENSE NOTICE.md docs/index.md .gitignore \
         docs/install.md docs/customization.md docs/troubleshooting.md docs/security.md CHANGELOG.md \
         image/Containerfile \
         scripts/lib.sh scripts/check-env.sh scripts/pin-base-digest.sh scripts/build-image.sh scripts/smoke-test.sh; do
  [[ -f "${root}/${f}" ]] && ok "file exists: ${f}" || bad "file missing: ${f}"
done

for d in image/config desktop/shell desktop/launcher desktop/settings \
         shared/ui shared/theme shared/system-api scripts tests/unit; do
  [[ -d "${root}/${d}" ]] && ok "dir exists: ${d}" || bad "dir missing: ${d}"
done

for s in "${root}"/scripts/*.sh "${root}"/tests/unit/*.sh; do
  bash -n "${s}" 2>/dev/null && ok "syntax ok: ${s#"${root}"/}" || bad "syntax error: ${s#"${root}"/}"
done

# The licence is named the same way everywhere (NOTICE.md promises this).
head -n 1 "${root}/LICENSE" | grep -q '^MIT License$' && ok "LICENSE is the MIT licence" || bad "LICENSE is not the MIT licence"
grep -q '^License:[[:space:]]*MIT$' "${root}/packaging/vylo-pip.spec" && ok "spec says MIT" || bad "spec licence differs"
grep -q 'org.opencontainers.image.licenses="MIT"' "${root}/image/Containerfile" && ok "Containerfile says MIT" || bad "Containerfile licence differs"
grep -rlq '"License": "MIT"' "${root}/image/config" && ok "metadata files say MIT" || bad "metadata licence differs"
if grep -rh '"License"' "${root}/image/config" | grep -vq '"MIT"'; then bad "a metadata file names another licence"; else ok "no metadata file names another licence"; fi

# Containerfile must pin an explicit Fedora release, never 'latest'.
grep -Eq '^ARG BASE_IMAGE=quay\.io/fedora/fedora-bootc:[0-9]+$' "${root}/image/Containerfile" \
  && ok "Containerfile pins an explicit Fedora release" || bad "Containerfile base is not an explicit release tag"
! grep -Eqi ':latest' "${root}/image/Containerfile" \
  && ok "Containerfile does not use :latest" || bad "Containerfile uses :latest"

# No obvious hard-coded secrets or destructive commands in scripts/Containerfile.
if grep -Eniq '(password|passwd|secret|token)[[:space:]]*=|rm -rf|mkfs|dd if=|chpasswd' \
     "${root}"/scripts/*.sh "${root}/image/Containerfile"; then
  bad "found a secret-like or destructive pattern in scripts/Containerfile"
else
  ok "no secret-like or destructive patterns in scripts/Containerfile"
fi

# Docs must not claim the OS boots or has a working desktop.
if grep -Eniq 'bootable (and )?(verified|works)|already boots|working desktop (is )?(available|ready)' \
     "${root}/README.md" "${root}"/docs/*.md; then
  bad "docs contain a claim that the OS boots / has a working desktop"
else
  ok "docs make no false boot/desktop claims"
fi

echo
echo "[vylo] Result: ${pass} passed, ${failed} failed"
(( failed == 0 ))
