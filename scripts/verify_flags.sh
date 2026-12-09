#!/usr/bin/env bash
# Dump the usage text of every Schrodinger tool this pipeline calls, from the
# INSTALLED build, so that no command line is written from memory.
#
#     bash scripts/verify_flags.sh            # write the dumps, for you to read
#     bash scripts/verify_flags.sh --confirm  # after reading them, write the sentinel
#
# CLAUDE.md section 0: "never guess a flag". The Snakefile refuses to run any rule
# that invokes a Schrodinger tool until the sentinel file exists, so this is
# enforced by the pipeline rather than by anyone's memory.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$REPO_ROOT/config/config.yaml"
XDISK=$(awk -F': *' '/^xdisk_root:/ {print $2; exit}' "$CONFIG" | tr -d '"'"'"' \r')
OUT="$XDISK/00_verification"
SENTINEL="$OUT/VERIFIED"

CONFIRM=0
[ "${1:-}" = "--confirm" ] && CONFIRM=1

if [ -z "${SCHRODINGER:-}" ]; then
    echo "ERROR: \$SCHRODINGER is not set. Load the modules first:" >&2
    echo "    module load contrib/1.0 && module load xiongr/schrodinger/2025.1" >&2
    exit 1
fi

mkdir -p "$OUT"

if [ "$CONFIRM" -eq 1 ]; then
    if [ ! -f "$OUT/_index.txt" ]; then
        echo "ERROR: no dumps found. Run without --confirm first." >&2
        exit 1
    fi
    cat > "$SENTINEL" <<EOF
Schrodinger tool usage verified against the installed build.

Release:  $("$SCHRODINGER/version.txt" 2>/dev/null || cat "$SCHRODINGER/version.txt" 2>/dev/null || echo "see version.txt")
Path:     $SCHRODINGER
Host:     $(hostname)
By:       $(whoami)
Date:     $(date -u '+%Y-%m-%dT%H:%M:%SZ')

Signed off by a human who READ the dumps in this directory.
Delete this file after any Schrodinger upgrade.
EOF
    echo "Sentinel written: $SENTINEL"
    echo "Snakemake rules that call Schrodinger tools will now run."
    exit 0
fi

# Tools this pipeline calls, in pipeline order.
TOOLS="
prepwizard
sitemap
glide
glide_sort
ligprep
epik
prime_mmgbsa
ifd
canvas
qikprop
ligand_strain
structconvert
run
"

: > "$OUT/_index.txt"
echo "Dumping usage text to $OUT"
echo

for t in $TOOLS; do
    # Tools live either at $SCHRODINGER/<tool> or $SCHRODINGER/utilities/<tool>.
    bin=""
    for cand in "$SCHRODINGER/$t" "$SCHRODINGER/utilities/$t"; do
        [ -x "$cand" ] && { bin="$cand"; break; }
    done

    if [ -z "$bin" ]; then
        printf '  %-16s NOT FOUND\n' "$t"
        printf '%-16s NOT FOUND\n' "$t" >> "$OUT/_index.txt"
        continue
    fi

    dump="$OUT/${t}.usage.txt"
    {
        echo "### tool:   $t"
        echo "### binary: $bin"
        echo "### date:   $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
        echo "### NOTE: captured from the installed build. Trust THIS, not documentation"
        echo "###       for another release, and not anyone's memory."
        echo
        # Different tools expose usage differently; capture whichever responds.
        # Failures are expected and non-fatal, hence the guards.
        echo "--- [-h] ---";    "$bin" -h    2>&1 | head -120 || true
        echo
        echo "--- [-help] ---"; "$bin" -help 2>&1 | head -120 || true
    } > "$dump" 2>&1 || true

    lines=$(wc -l < "$dump")
    printf '  %-16s %s lines\n' "$t" "$lines"
    printf '%-16s %s\n' "$t" "$dump" >> "$OUT/_index.txt"
done

cat <<EOF

Dumps written to: $OUT

NOW READ THEM. In particular confirm, for this 2025-1 build:
  * the host/parallelism flag (the architecture assumes work stays on the
    allocated node rather than submitting further SLURM jobs -- see
    docs/PIPELINE_ARCHITECTURE.md section 2)
  * how each tool takes its job name and output directory
  * prepwizard: the options for protonation, tautomers and whether it would try
    to use Prime for loop repair
  * sitemap: how to restrict the search to specified residues, and what the
    output reports
  * glide: precision selection and how grids are supplied

Then record the real flags in the Snakefile, replacing every line marked
"# VERIFY:", and run:

    bash scripts/verify_flags.sh --confirm
EOF
