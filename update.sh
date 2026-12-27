#!/usr/bin/env bash
# CleanPanel update script.
# Downloads a CleanPanel release tarball from
# github.com/CleanPanel/CleanPanel/releases, verifies its SHA256
# (published checksum asset, else the GitHub release asset digest),
# backs up the current install, replaces it and restarts the service.
# Verification happens BEFORE the service is stopped; an unverified or
# mismatched download aborts with the running panel untouched.
#
#   Pin a version :  sudo CLEANPANEL_VERSION=1.1.4 bash update.sh
#   Override      :  ALLOW_UNVERIFIED=1 skips a *missing* checksum only
#                    (INSECURE, emergencies only; a mismatch always aborts).
#
# The release asset is a tarball named
# cleanpanel-<version>-linux-amd64.tar.gz containing the cleanpanel binary,
# the web/ dashboard files and a VERSION file.
# Edit the variables below to match your setup before running this script.
# Run as root or with sudo.

set -euo pipefail

# --- Settings (edit these) ---
INSTALL_DIR="/opt/cleanpanel"
BINARY_PATH="${INSTALL_DIR}/cleanpanel"
SERVICE_NAME="cleanpanel"
REPO="CleanPanel/CleanPanel"
CLEANPANEL_VERSION="${CLEANPANEL_VERSION:-}"
ALLOW_UNVERIFIED="${ALLOW_UNVERIFIED:-0}"
# ------------------------------

info() { printf '  %s\n' "$*"; }
warn() { printf '  !! %s\n' "$*" >&2; }
die()  { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

dl() { curl -fL --retry 2 -o "$2" "$1"; }

# verify_sha256 FILE EXPECTED LABEL — returns 1 on missing/mismatched
# checksum. ALLOW_UNVERIFIED=1 bypasses a *missing* checksum only (loudly);
# a mismatch always fails.
verify_sha256() {
    local file="$1" expected="${2:-}" label="$3" actual
    expected="$(printf '%s' "$expected" | tr 'A-F' 'a-f' | sed 's/^sha256://')"
    if ! printf '%s' "$expected" | grep -qE '^[0-9a-f]{64}$'; then
        if [ "$ALLOW_UNVERIFIED" = "1" ]; then
            warn "ALLOW_UNVERIFIED=1: using $label WITHOUT checksum verification (insecure)."
            return 0
        fi
        warn "No SHA256 checksum available for $label."
        return 1
    fi
    actual="$(sha256sum "$file" | awk '{print $1}')"
    if [ "$actual" != "$expected" ]; then
        warn "SHA256 mismatch for $label (expected $expected, got $actual)."
        return 1
    fi
    info "SHA256 verified: $label"
}

# gh_download_verified REPO TAG ASSET_PATTERN DEST LABEL
# TAG is a release tag (e.g. v1.2.3) or "latest". Downloads the matching
# release asset and verifies it against the release's checksum asset
# (<asset>.sha256, <asset>.dgst, checksums.txt, ...) or, failing that, the
# GitHub asset digest from the same release metadata. Dies fail-closed.
gh_download_verified() {
    local repo="$1" tag="$2" pattern="$3" dest="$4" label="$5"
    local json info asset_name url digest cksum_url cksum_file expected api_url
    json="$(mktemp)"
    if [ "$tag" = "latest" ]; then
        api_url="https://api.github.com/repos/${repo}/releases/latest"
    else
        api_url="https://api.github.com/repos/${repo}/releases/tags/${tag}"
    fi
    curl -fsSL -H 'Accept: application/vnd.github+json' \
        -H 'User-Agent: cleanpanel-installer' "$api_url" -o "$json" \
        || { rm -f "$json"; die "Could not query GitHub release info for $label ($repo $tag)."; }
    info="$(python3 - "$json" "$pattern" <<'PYEOF'
import fnmatch, json, sys
data = json.load(open(sys.argv[1]))
pattern = sys.argv[2]
assets = data.get("assets", [])
match = next((a for a in assets if fnmatch.fnmatch(a["name"], pattern)), None)
if not match:
    sys.exit(1)
name = match["name"]
ck_names = [name + ".sha256", name + ".dgst", "checksums.txt", "SHA256SUMS",
            "sha256sums.txt", "checksums.sha256"]
ck = next((a for a in assets if a["name"] in ck_names), None)
print("\t".join([name, match["browser_download_url"],
                 match.get("digest") or "",
                 ck["browser_download_url"] if ck else ""]))
PYEOF
)" || { rm -f "$json"; die "Release asset '$pattern' not found for $label ($repo $tag)."; }
    rm -f "$json"
    asset_name="$(printf '%s' "$info" | cut -f1)"
    url="$(printf '%s' "$info" | cut -f2)"
    digest="$(printf '%s' "$info" | cut -f3)"
    cksum_url="$(printf '%s' "$info" | cut -f4)"
    info "Downloading $label ($asset_name)"
    dl "$url" "$dest" || die "Download failed: $label"
    expected=""
    if [ -n "$cksum_url" ]; then
        cksum_file="$(mktemp)"
        if dl "$cksum_url" "$cksum_file"; then
            expected="$(python3 - "$cksum_file" "$asset_name" <<'PYEOF'
import re, sys
text = open(sys.argv[1], errors="replace").read()
name = sys.argv[2]
m = re.search(r'SHA2-256=\s*([0-9a-fA-F]{64})', text)  # Xray .dgst format
if m:
    print(m.group(1)); sys.exit(0)
lines = [l for l in text.splitlines() if l.strip()]
for line in lines:
    hexes = [p for p in line.split() if re.fullmatch(r'[0-9a-fA-F]{64}', p)]
    if hexes and (name in line or len(lines) == 1):
        print(hexes[0]); sys.exit(0)
PYEOF
)"
        fi
        rm -f "$cksum_file"
    fi
    [ -n "$expected" ] || expected="$digest"
    verify_sha256 "$dest" "$expected" "$label" \
        || die "Refusing to install unverified $label. Set ALLOW_UNVERIFIED=1 to override (insecure)."
}

if [ -n "$CLEANPANEL_VERSION" ]; then
  CP_TAG="v${CLEANPANEL_VERSION#v}"
  echo "Downloading CleanPanel ${CP_TAG} (pinned, checksum-verified)..."
else
  CP_TAG="latest"
  echo "Downloading the latest CleanPanel release (checksum-verified)..."
fi
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
gh_download_verified "$REPO" "$CP_TAG" 'cleanpanel*linux-amd64.tar.gz' \
  "${TMP_DIR}/cleanpanel.tar.gz" "CleanPanel ${CP_TAG}"

echo "Stopping ${SERVICE_NAME}..."
systemctl stop "${SERVICE_NAME}"

echo "Backing up current install to ${INSTALL_DIR}.bak..."
rm -rf "${INSTALL_DIR}.bak"
cp -a "${INSTALL_DIR}" "${INSTALL_DIR}.bak"

echo "Installing new version..."
tar -xzf "${TMP_DIR}/cleanpanel.tar.gz" -C "${INSTALL_DIR}"
chmod 755 "${BINARY_PATH}"

echo "Starting ${SERVICE_NAME}..."
systemctl start "${SERVICE_NAME}"
systemctl status "${SERVICE_NAME}" --no-pager || true

echo "Update complete. Verify the version in the dashboard."
echo "If the new version does not work, restore the backup:"
echo "  systemctl stop ${SERVICE_NAME}"
echo "  rm -rf ${INSTALL_DIR} && mv ${INSTALL_DIR}.bak ${INSTALL_DIR}"
echo "  systemctl start ${SERVICE_NAME}"
