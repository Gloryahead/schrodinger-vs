"""Stage 1 gate: does a SiteMap site overlap the RRM2 fragment site, and how often?

Called by the Snakemake rule `site_presence`.

STATUS: the output-parsing section is DELIBERATELY INCOMPLETE. SiteMap's output
file names and columns vary by release, and writing a parser from memory is exactly
what CLAUDE.md section 0 forbids. Run one SiteMap job, look at what it actually
produces in $XDISK/04_sitemap/<model_id>/, then complete `parse_sitemap_output`.
Everything around it -- the overlap logic, the aggregation, the gate arithmetic and
the report -- is complete and does not depend on that format.
"""

from __future__ import annotations

import os
import sys
from pathlib import Path

# Snakemake injects this object when run as a script: directive.
snakemake = globals().get("snakemake")  # noqa: F821


def parse_sitemap_output(model_dir: Path) -> list[dict]:
    """Return one dict per SiteMap site found for this model.

    Expected keys:
        site_id   : int or str
        residues  : set[int]   -- residue numbers lining the site
        score     : float|None -- SiteScore, if reported
        dscore    : float|None -- Dscore (druggability), if reported
        volume    : float|None

    TO COMPLETE: read $XDISK/00_verification/sitemap.usage.txt and one real output
    directory, then parse the actual files. Do not guess the format.
    """
    raise NotImplementedError(
        f"\nSiteMap output parsing is not implemented yet.\n"
        f"Look at what SiteMap actually wrote in:\n"
        f"    {model_dir}\n"
        f"and at the usage dump in 00_verification/sitemap.usage.txt, then complete\n"
        f"parse_sitemap_output() in scripts/site_presence.py.\n"
        f"This is intentional: the format is release-specific and must be read, not assumed.\n"
    )


def overlap(site_residues: set[int], target_residues: list[int]) -> int:
    """How many of the target site's residues line this SiteMap site."""
    return len(site_residues & set(target_residues))


def main() -> int:
    sitemap_dir = Path(snakemake.params.sitemap_dir)
    # Residue numbering is PER RECEPTOR. 1WF0 uses its own 1..88 scheme; 4BS2 chain A
    # is in UniProt numbering. Comparing a SiteMap site against the wrong scheme
    # yields zero overlap, which looks exactly like "no site here".
    residues_by_pdb = dict(snakemake.params.residues_by_pdb)
    offset_by_pdb = dict(snakemake.params.offset_by_pdb)
    canonical = list(snakemake.params.canonical_residues)
    min_overlap = int(snakemake.params.min_overlap)
    min_frac = float(snakemake.params.min_frac)

    model_dirs = sorted(p for p in sitemap_dir.iterdir() if p.is_dir())
    rows: list[tuple] = []

    for md in model_dirs:
        model_id = md.name
        entry = model_id.split("_m")[0]
        if entry not in residues_by_pdb:
            raise RuntimeError(
                f"No site residues configured for entry '{entry}' (model {model_id}). "
                f"Known entries: {sorted(residues_by_pdb)}. Refusing to score a model "
                f"against a numbering scheme that was never established for it."
            )
        target = residues_by_pdb[entry]
        try:
            sites = parse_sitemap_output(md)
        except NotImplementedError as exc:
            print(str(exc), file=sys.stderr)
            return 2

        # Best-overlapping site for this model, if any.
        best = None
        for s in sites:
            ov = overlap(set(s["residues"]), target)
            if best is None or ov > best[0]:
                best = (ov, s)

        if best is None:
            rows.append((model_id, 0, 0, None, None, "NO_SITE_FOUND"))
        else:
            ov, s = best
            verdict = "SITE_PRESENT" if ov >= min_overlap else "SITE_ELSEWHERE"
            rows.append((model_id, len(sites), ov, s.get("score"), s.get("dscore"), verdict))

    # --- table ---
    out_table = Path(snakemake.output.table)
    out_table.parent.mkdir(parents=True, exist_ok=True)
    with out_table.open("w") as fh:
        fh.write("model_id\tn_sites\toverlap_with_target\tsitescore\tdscore\tverdict\n")
        for r in rows:
            fh.write("\t".join("" if v is None else str(v) for v in r) + "\n")

    # --- gate arithmetic ---
    n_total = len(rows)
    n_present = sum(1 for r in rows if r[5] == "SITE_PRESENT")
    frac = (n_present / n_total) if n_total else 0.0
    passed = frac >= min_frac

    by_entry: dict[str, list[int]] = {}
    for r in rows:
        entry = r[0].split("_m")[0]
        by_entry.setdefault(entry, []).append(1 if r[5] == "SITE_PRESENT" else 0)

    # --- report ---
    with Path(snakemake.output.report).open("w") as fh:
        fh.write("# Stage 1 Gate Report — RRM2 site presence across the NMR ensembles\n\n")
        fh.write(f"Target site, canonical (UniProt Q13148) numbering: {canonical}\n\n")
        fh.write("Each entry is scored in **its own deposited numbering**, because the "
                 "two entries do not share one:\n\n")
        fh.write("| PDB | site residues as numbered in that entry | offset to UniProt |\n")
        fh.write("| --- | --- | --- |\n")
        for pdb in sorted(residues_by_pdb):
            off = offset_by_pdb.get(pdb, 0)
            fh.write(f"| {pdb.upper()} | {residues_by_pdb[pdb]} | "
                     f"{'+' + str(off) if off else 'none (already UniProt)'} |\n")
        fh.write("\n")
        fh.write(f"- Models examined: **{n_total}**\n")
        fh.write(f"- Models with a SiteMap site overlapping >= {min_overlap} target residues: "
                 f"**{n_present}**\n")
        fh.write(f"- Fraction: **{frac:.2f}** (threshold {min_frac:.2f})\n")
        fh.write(f"- **GATE: {'PASS' if passed else 'FAIL'}**\n\n")

        fh.write("## Per entry\n\n| PDB | models | site present | fraction |\n")
        fh.write("| --- | --- | --- | --- |\n")
        for entry, vals in sorted(by_entry.items()):
            fh.write(f"| {entry} | {len(vals)} | {sum(vals)} | {sum(vals)/len(vals):.2f} |\n")

        fh.write("\n## How to read this\n\n")
        if passed:
            fh.write(
                "The site is present in enough models to proceed. Cluster the models in "
                "which it is present by RMSD over the site residues, and build one grid "
                "per cluster representative.\n\n"
                "**Carry forward honestly:** the receptors were selected for having the "
                "pocket. State that in the methods.\n"
            )
        else:
            fh.write(
                "The site is NOT reliably present. Under CLAUDE.md section 0 the gate is "
                "binding: stop and report, do not proceed to docking.\n\n"
                "This is the same answer the NTD site gave (see M0_site_reassessment.md): "
                "a pocket that appears in a minority of conformers is a property of the "
                "model more than of the protein. It is a real finding, and it is cheap at "
                "this stage and expensive after compounds have been purchased.\n\n"
                "Options: cosolvent/mixed-solvent MD to test for a cryptic pocket that "
                "opens dynamically; a fragment-first strategy; or reporting the negative.\n"
            )

        fh.write(
            "\n## Caveat\n\n"
            "The threshold above is a **placeholder** from config.yaml. CLAUDE.md: "
            "thresholds there are starting points. Look at the distribution of SiteScore "
            "and overlap across models before treating any cutoff as meaningful, and set "
            "it from the data rather than from this file's default.\n"
        )

    print(f"models={n_total} site_present={n_present} fraction={frac:.2f} "
          f"gate={'PASS' if passed else 'FAIL'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
