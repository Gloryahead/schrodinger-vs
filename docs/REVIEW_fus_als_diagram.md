# Pipeline Review — the FUS-ALS diagram

Date: 2026-12-09 · Review mode, `CLAUDE.md` §6. The user supplied this diagram as the model
for the TDP-43 pipeline ("I want to develop a pipeline like this"). Problems are ranked by
severity. Nothing in the diagram was executed or verified computationally; identifiers were
not checked at source (§11).

---

## Critical — these invalidate the output

**1. There is no docking-validation module.** The flow runs Target Selection → Library →
Screening Cascade → Refinement → Ranking. Nothing redocks a co-crystallised ligand, and
nothing measures enrichment against known actives. This is the same failure that stopped
the TDP-43 pipeline at M0, and here it is baked into the architecture across ten targets at
once. **A ranked hit list from an unvalidated cascade cannot be distinguished from a ranked
list of random compounds.** Everything downstream — MD, FEP+, the weighted score — inherits
this. Fix: insert a validation gate between Module 1 and Module 3, per target, and drop any
target that fails it.

**2. The library is infeasible at the stated precision.** ZINC20 (~1.2B) plus Enamine REAL
(~3B) is roughly 4 billion compounds, and the diagram runs them through Glide HTVS for
**ten targets** — order 10¹⁰–10¹¹ docking runs. No academic allocation does this. Either
adopt an ML-guided approach (Active Learning Glide, licence permitting), pharmacophore or
shape pre-filters, or 2D similarity pre-selection — and run a pilot benchmark
(compounds/CPU-hour at each precision) before committing. The diagram's own library counts
also need verifying at source rather than being quoted from memory.

**3. Protein-trained scoring applied to RNA targets with no caveat.** T7 (MAPT exon 10
stem-loop) and T8 (MAPT 3'UTR G-quadruplex) go through the same Glide HTVS→SP→XP→MM-GBSA
cascade as the eight protein targets. Glide and MM-GBSA are developed and validated
primarily for proteins; RNA docking is poorly validated, RNA is conformationally dynamic,
and a G-quadruplex additionally depends on coordinated cations that the standard setup will
not handle correctly. These two targets need a separate, explicitly lower-confidence track
or they should be dropped.

**4. FEP+ is applied across a non-congeneric hit list.** FEP+ ΔΔG carries 15% of the score
for every compound, across ten unrelated targets. Relative FEP+ is valid for congeneric
series sharing a core with small perturbations, with a trustworthy starting pose, after
benchmarking against experimental affinities for that target. It is not a general-purpose
ranking tool for a diverse hit list. The "12 λ windows" figure is also stated as fixed —
verify the default protocol in your installed release rather than hard-coding it.

## Serious — these distort the ranking

**5. NGS evidence is scored per compound.** Module 5's output feeds the 10% "NGS validation"
criterion. Omics evidence is a property of the **target**, not of the compound: it takes the
same value for every compound screened against a given target, so within a target it adds a
constant and changes nothing, while across targets it silently shifts whole blocks of
compounds. Use it where it belongs — in Module 1, to choose and rank targets — and drop it
from the per-compound score.

**6. Ten targets are ranked in one list.** Docking scores, MM-GBSA energies and FEP+ values
are not comparable across different proteins and different sites. A single "Ranked hit list"
pooling ten targets compares numbers that have no common scale. Normalise within each
target, then present per-target lists; a cross-target ranking needs target-level criteria,
not compound-level ones.

**7. Docking (20%) and MM-GBSA (20%) double-count.** They are strongly correlated and both
scale with ligand size, so 40% of the score rides on essentially one axis, and the
composite will favour large molecules. Report ligand-efficiency-normalised values alongside
raw scores, and either merge these two criteria or down-weight them jointly.

**8. "Axis proximity" (10%) is undefined.** No criterion goes into a weighted score without
an exact definition — what is measured, in what units, how normalised, and what counts as
missing. Define it or drop it.

**9. The weights are asserted, with no sensitivity analysis.** 20/20/15/15/10/10/10 is a
choice presented as a result. Perturb the weights (±50%, plus random draws), report top-N
overlap and Kendall's τ, and promote only compounds whose rank is stable across weightings.

**10. Missing data has no policy.** Most compounds will have no FEP+ value, since FEP+ is
affordable only for a top tier. If those are zero-filled, every compound that was too
low-ranked to earn an FEP+ calculation is punished twice. Renormalise weights over available
criteria, or use confidence tiers.

## Also required

**11. Every identifier needs verifying at source.** Ten PDB IDs and six GEO/ENCODE
accessions are asserted. Confirm each PDB entry is the protein, construct and site claimed —
checking resolution, missing loops, mutations and what is actually bound — and confirm each
accession's design, tissue, genotype and sample size before any of it is used. One
mis-annotated accession invalidates Module 5; one wrong PDB entry invalidates a target.

**12. The pipeline ends at a ranked hit list.** There is no experimental validation plan, no
success criteria, no falsification criterion. Define before testing: how many compounds get
bought, what hit rate counts as success, and what result would say the pipeline failed.

**13. Ten targets is too many to screen.** Rank them by evidence plus ligandability and drop
or defer the weakest rather than carrying all ten through every module. The cost scales
linearly in targets and the attention available per target does not.

**14. MD protocol is under-specified.** "100 ns" with no mention of replicates. Pose
stability needs ≥3 independent runs with different seeds, plus convergence analysis;
a single trajectory tells you little.

**15. Target rationale is mixed.** The title says FUS-ALS, but T7, T8 and T9 are MAPT/tau and
T10 is a potassium channel. That may be deliberate, but the diagram should state the
rationale linking each target to the disease hypothesis, with evidence strength marked per
target (strong / weak / absent).

## What is good

The modular structure, the explicit funnel, the separation of screening from refinement, and
the intent to integrate orthogonal evidence are all sound. The architecture is reasonable;
it is missing its validation gate and it is over-scoped. Fix 1, 2, 5 and 12, cut the target
list, and this becomes a defensible pipeline.
