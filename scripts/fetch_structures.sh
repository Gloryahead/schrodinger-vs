#!/usr/bin/env bash
# Download the receptor structures and record a manifest.
#
#     bash scripts/fetch_structures.sh
#
# Downloads are written read-only (CLAUDE.md section 5: keep raw inputs read-only)
# with checksums, so a silent change upstream is detectable rather than invisible.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$REPO_ROOT/config/config.yaml"
XDISK=$(awk -F': *' '/^xdisk_root:/ {print $2; exit}' "$CONFIG" | tr -d '"'"'"' \r')
OUT="$XDISK/01_structures"

mkdir -p "$OUT"

# Receptors. See docs/M1_screening_design.md section 1.
#   1WF0 - solution NMR, isolated RRM2 (193-267), APO: no nucleic acid, no ligand. PRIMARY.
#   4BS2 - solution NMR, tandem RRM1-RRM2 (102-269) + 12-nt UG-rich RNA. CHECK receptor.
PDB_IDS="1WF0 4BS2"

MANIFEST="$OUT/manifest.tsv"
printf 'pdb_id\tfile\tbytes\tsha256\tdownloaded_utc\tsource_url\n' > "$MANIFEST"

for id in $PDB_IDS; do
    lower=$(echo "$id" | tr '[:upper:]' '[:lower:]')
    # Full PDB entry: NMR entries carry ALL models, which is the point -- we need
    # the whole ensemble, not a representative.
    url="https://files.rcsb.org/download/${id}.pdb"
    dest="$OUT/${lower}.pdb"

    if [ -f "$dest" ]; then
        echo "  exists   $id  ($dest)"
    else
        echo "  fetching $id ..."
        # -f: fail on HTTP error rather than writing an error page as a structure.
        curl -fsSL "$url" -o "$dest.part"
        mv "$dest.part" "$dest"
        chmod 444 "$dest"          # read-only: raw input
    fi

    bytes=$(wc -c < "$dest" | tr -d ' ')
    sha=$(sha256sum "$dest" | awk '{print $1}')
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$id" "$dest" "$bytes" "$sha" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$url" >> "$MANIFEST"

    # Report the model count: NMR entries should have many.
    nmodels=$(grep -c '^MODEL ' "$dest" || true)
    printf '           %s: %s models, %s bytes\n' "$id" "${nmodels:-0}" "$bytes"
done

echo
echo "Manifest: $MANIFEST"
cat <<'EOF'

SANITY CHECKS before going further -- do these by eye, they are quick and they
catch the errors that are expensive later:

  1WF0 should report 20 models, one protein chain, NO nucleic acid, NO ligand.
       It carries RIKEN cloning tags (GSSGSSG ... GPSSG) which must be stripped
       before gridding -- they are not part of the protein.

  4BS2 should report 20 models, protein PLUS a 12-nt RNA chain
       (5'-GUGUGAAUGAAU-3'). The RNA is DELETED during preparation; that deletion
       is a recorded decision, not an accident.

  If either reports 1 model, you have downloaded a single-model file and the
  whole ensemble argument collapses. Stop and check.
EOF
