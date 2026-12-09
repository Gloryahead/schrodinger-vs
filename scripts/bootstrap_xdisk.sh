#!/usr/bin/env bash
# Create the /xdisk data tree for this project.
#
# Run once, on Puma, from the repo root:
#     bash scripts/bootstrap_xdisk.sh
#
# Reads xdisk_root from config/config.yaml so nothing hard-codes the path.
# Safe to re-run: creates only what is missing and never deletes anything.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$REPO_ROOT/config/config.yaml"

[ -f "$CONFIG" ] || { echo "ERROR: $CONFIG not found. Run from the repo." >&2; exit 1; }

# Flat top-level key; deliberately simple so this works without pyyaml.
XDISK=$(awk -F': *' '/^xdisk_root:/ {print $2; exit}' "$CONFIG" | tr -d '"'"'"' \r')
[ -n "$XDISK" ] || { echo "ERROR: xdisk_root not found in $CONFIG" >&2; exit 1; }

echo "Repo:  $REPO_ROOT"
echo "XDisk: $XDISK"
echo

# Subdirectory names, kept in step with config.yaml 'dirs:'
SUBDIRS="
00_verification
01_structures
02_models
03_prepared
04_sitemap
05_grids
06_library
07_docking
08_analysis
99_logs
99_scratch
"

parent=$(dirname "$XDISK")
if [ ! -d "$parent" ]; then
    echo "ERROR: parent directory does not exist: $parent" >&2
    echo "Check your /xdisk allocation is active. UA /xdisk allocations expire and are" >&2
    echo "renewed by the PI; an expired allocation looks exactly like a missing path." >&2
    exit 1
fi

created=0
for d in $SUBDIRS; do
    target="$XDISK/$d"
    if [ -d "$target" ]; then
        printf '  exists   %s\n' "$d"
    else
        mkdir -p "$target"
        printf '  CREATED  %s\n' "$d"
        created=$((created + 1))
    fi
done

# Marker so a stray script can find the data root without the config.
printf '%s\n' "$XDISK" > "$XDISK/.project_root"

cat > "$XDISK/README.txt" <<EOF
TDP-43 structure-based screening - DATA ROOT

Code lives in a git checkout (see .repo_origin below); this tree holds data only.
Nothing here is in version control. Everything here is regenerable from the repo
plus the recorded manifests - except raw downloads, which are kept read-only.

Created: $(date -u '+%Y-%m-%dT%H:%M:%SZ')
By:      $(whoami) on $(hostname)
EOF
printf '%s\n' "$REPO_ROOT" > "$XDISK/.repo_origin"

echo
echo "Done. $created directory(ies) created."
echo
echo "Next:"
echo "  1. bash scripts/fetch_structures.sh"
echo "  2. bash scripts/verify_flags.sh          # dumps tool usage for review"
echo "  3. bash scripts/verify_flags.sh --confirm # after you have READ the dumps"
