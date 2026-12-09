# Screening design — receptor, library, and the SPR gate

Date: 2026-12-09. Answers the two direct questions: **which PDB entry to screen** and
**which compound database to use**, for a campaign of HTVS → buy → SPR → analogues → retest.

---

## 0. This plan resolves the M0 gate — by a different route

`M0_gate_report.md` failed the pipeline at M2 because there is no small-molecule co-crystal
of TDP-43 (so no redocking) and no verified actives (so no retrospective enrichment). That
has not changed and will not change.

**SPR changes what the gate can be.** Instead of validating the docking retrospectively
against known actives, the campaign validates it **prospectively**: predictions are made,
compounds are bought, and SPR says whether the predictions were right. This is option A of
`M0_gate_report.md` §7 and it is a legitimate, publishable design — on three conditions,
which are binding:

1. **The docking score is not the result.** The SPR outcome is. Every document describes
   the screen as hypothesis-generating until the SPR data exist.
2. **The success criteria are fixed before any compound is bought** (§5). A hit rate is
   only meaningful against a number written down in advance.
3. **The purchase list includes controls** (§5), or the experiment measures nothing.

## 1. Receptor — which PDB entry

### Verified facts about every candidate (checked at source, 2026-12-09)

| PDB | Method | Res. | Covers | Contents | Verdict |
| --- | --- | --- | --- | --- | --- |
| **1WF0** | Solution NMR, 20 models | — | **RRM2 alone** (Q13148 193–267) | single protein chain, 88 aa incl. RIKEN `GSSGSSG…GPSSG` tags. **No nucleic acid, no ligand — genuinely apo** | **Primary receptor** |
| **4BS2** | Solution NMR, 20 models | — | **tandem RRM1–RRM2** (102–269) | protein + 12-nt UG-rich RNA `5'-GUGUGAAUGAAU-3'`. No small molecule | **Secondary receptor** |
| 4IUF | X-ray | 2.75 Å | RRM1 only (103–179) | + 9-nt ssDNA with a modified nucleotide | wrong domain for this site |
| 4Y0F | X-ray | 2.65 Å | RRM1 (103 aa + His tag) | + 10-nt ssDNA, 2 copies | **caution: primary citation is the D169G mutation study — verify the construct is WT before any use** |
| 4Y00 | X-ray | 3.00 Å | RRM1 region | — | same caution; same study family |
| 7PY2 | cryo-EM | 2.59 Å | **fibril**, ordered core 282–360 | LCD filament, 4 chains | **irrelevant to this site** |
| 8CG3 | cryo-EM | 2.39 Å | **fibril**, FTLD-TDP type A | LCD filament, 5 chains | **irrelevant to this site** |

### Recommendation: **1WF0 as primary, 4BS2 as the independent check**

**Target the RRM2 fragment site — residues G245, E246, H256, I257, S258.** That site is the
only place on TDP-43 where a small molecule has been *observed* binding (NMR chemical-shift
perturbations, *Int. J. Mol. Sci.* 2019, 20(13):3230), rather than predicted to bind.

**Why 1WF0 is primary:** it is the only structure that covers RRM2 *and* is genuinely apo.
Every other candidate has nucleic acid occupying the surface, which would have to be deleted
— leaving a groove that was shaped by a ligand you then removed. 1WF0 never had one.

**Why 4BS2 is the check, and not optional:** the fragment screen that defined this site was
run on the **tandem RRM construct**, so 4BS2 is the context in which the site was
experimentally established. Docking into both and keeping compounds that score in both
directly addresses the conformer-dependence problem that sank the NTD site
(`M0_site_reassessment.md` §1). Delete the RNA, and say so in the methods.

**Both are NMR ensembles, so use them as ensembles.** 20 models each. Do not pick model 1
and call it the structure. Generate grids across a representative subset and require a
compound to score consistently — ensemble docking is also your replacement for Induced Fit
Docking, and it is more transparent than IFD anyway.

### How many receptors, concretely

**2 PDB entries. 40 deposited models. An expected 4–10 grids — the exact number is decided
by a measurement, not chosen.**

| Step | What | Expected count |
| --- | --- | --- |
| PDB entries | 1WF0 (primary), 4BS2 (check) | **2** |
| Deposited NMR models | 20 each | **40** |
| **Site-presence screen** | SiteMap on all 40 models; keep only models where the RRM2 site (G245/E246/H256/I257/S258) is actually present and open | **unknown — this is the measurement** |
| Cluster survivors | by RMSD over site residues | ~3–5 per entry |
| **Grids built** | one per cluster representative | **~4–10 total** |

**The site-presence screen is a gate, not a formality.** NMR ensembles vary, and a surface
pocket on a shallow site may be present in some models and collapsed in others. Three
outcomes, all informative:

- **Present in most models** → good. Build grids on cluster representatives and proceed.
- **Present in a minority** → the site is conformationally gated. Still screenable, but the
  report must say the receptor was selected for having the pocket, which is a bias worth
  declaring.
- **Present in almost none** → stop. That is the same answer the NTD gave, and it means
  this site is not screenable by docking either. Finding that out from 40 free models
  costs days; finding it out after buying compounds costs months.

### Where the grids are used in the cascade

Running every grid at every stage multiplies cost for no benefit. Use the funnel:

| Stage | Receptors | Rationale |
| --- | --- | --- |
| **HTVS** | **1** — the single most representative model | Cheapest possible pass over the full library. One receptor is enough to discard the obvious non-binders. |
| **SP** | **3–5** | Survivors re-docked across the ensemble; keep compounds scoring consistently, not just once. |
| **XP** | **all grids, both entries** | The consistency requirement across 1WF0 *and* 4BS2 is the point — it is what distinguishes a real site from a conformer artifact. |

A compound that scores well on one model and badly on the rest is an ensemble artifact.
Record per-compound score *variance* across the ensemble, not only the best score — that
variance is one of the most useful signals you will have, and it is free.

### Preparation notes specific to these entries

- **Strip the tags.** 1WF0 carries `GSSGSSG` / `GPSSG` cloning artifacts. They are not part
  of the protein and must not be near the grid.
- **Delete the RNA from 4BS2** and record the decision.
- **No missing-loop repair needed** on NMR structures, so the Prime/`psp_plop` capability
  matters less here than it would for a crystal structure.
- **Protonation at the site matters.** H256 is in the binding site, and its tautomer and
  charge state will materially change docking. Decide it explicitly with Epik/PROPKA and
  record the choice. `jaguar_pka` is licensed if the answer is contentious.
- Confirm the site is actually present and open across the ensemble models **before**
  committing to grids. If it is not, say so and stop — that is a finding.

## 2. Library — which database

The workflow is buy-then-test, so the governing constraint is not library size. It is
**"can I have this compound in two weeks."**

### Phase 1 — primary screen: an in-stock, lead-like, purchasable set

**ZINC confirmed as the source (user decision, 2026-12-09).** It is the right choice for a
buy-and-test campaign: free for academic use, and every entry carries vendor codes, so a
docking hit maps directly to a purchase order.

| Criterion | Choice | Reason |
| --- | --- | --- |
| Source | **ZINC**, restricted to the **in-stock / immediately purchasable** availability tier | Make-on-demand entries cannot ship on the timescale this campaign needs. Check whether ZINC20 or ZINC22 is current, at source. |
| Selection route | ZINC's **tranches**, which are already partitioned by molecular weight and logP | The lead-like window (MW ≈ 250–350, cLogP ≤ 3) maps onto a defined set of tranches, so the filtering is reproducible and citable rather than ad hoc |
| Size | **low millions, not billions** | One target, one HTVS pass, your allocation. Feasible and costable from the pilot benchmark. |
| **Do NOT use** | Enamine REAL at full scale in phase 1 | Billion-scale make-on-demand through exhaustive HTVS is not feasible and most of it cannot ship quickly. Hold REAL for the analogue phase. |

**Record, per `CLAUDE.md` §3 M3:** the ZINC version, the exact tranche list, the download
date, and a checksum of the downloaded files. These go in `run_manifest.json`. A screen you
cannot re-create from its manifest is not reproducible, and tranche contents change between
ZINC releases.

**Check availability again at purchase time.** "In stock" at download is not "in stock"
three months later, and a hit list where half the compounds have become unavailable is a
predictable, avoidable disappointment.

### Property filters — bias **lead-like / fragment-like**, not drug-like

This is the most important library decision, and it follows from the site:

- The RRM2 surface is **shallow**. A shallow site cannot bury a large ligand, so screening
  Ro5-sized drug-like compounds optimises for a score the pocket cannot deliver.
- Suggested starting ranges, to be tuned: **MW ≈ 250–350**, **cLogP ≤ 3**, low rotatable
  bond count, and **hard filtering on predicted solubility** (see §3 — this is not
  cosmetic).
- Rank by **ligand efficiency**, not raw Glide score. `CLAUDE.md` §3 M4 requires normalised
  values; here it is central, not a footnote.
- Remove PAINS, reactives and aggregators as **hard filters**, and report counts removed per
  filter.
- No CNS MPO gate at this stage. Binding first; brain penetration is a later problem and
  filtering for it now would discard chemical matter you cannot afford to lose.

### Phase 3 — analogues: **this is where Enamine REAL earns its place**

Once SPR confirms a hit, REAL's make-on-demand space is ideal for "SAR by catalogue" around
a confirmed scaffold. That is exactly the analogue step in your plan, and it is a far better
use of REAL than a billion-compound primary screen.

## 3. The SPR step — where this campaign will actually succeed or fail

Expect **weak hits**. Every known TDP-43 binder is ~90–150 µM. Plan for that honestly:

- **High concentrations are required**, so **compound solubility and DMSO tolerance decide
  what is testable.** A beautifully docked compound that precipitates at 200 µM yields
  nothing. Filter hard on predicted solubility before buying, and check again before
  running.
- **Aggregation is the dominant artifact** at these concentrations. Run with detergent
  (e.g. 0.01–0.05% Tween-20), and treat superstoichiometric or non-saturating binding as
  the artifact it almost certainly is.
- **Use a positive control for the surface.** UG-rich RNA binds the RRMs, so a UG-rich oligo
  confirms the immobilised protein is folded and active. Without that, a screen of all-
  negatives is uninterpretable — you cannot distinguish "no binders" from "dead chip".
- **Construct choice:** the published biophysics uses TDP-43 **102–269** (tandem RRMs) and
  **102–260**. Matching a published construct makes your data comparable and your controls
  meaningful.
- Expect **steady-state affinity** fitting rather than clean kinetics from fast on/off weak
  binders.
- **Counter-screen** against an unrelated immobilised protein to catch promiscuous binders.

## 4. Revised cascade for this campaign

1. **M1** — prepare 1WF0 (tags stripped) and 4BS2 (RNA deleted) as ensembles; site check.
2. **M2′** — *prospective* gate. No retrospective enrichment is possible; state it plainly.
3. **M3** — in-stock lead-like library, standardised, LigPrep/Epik, solubility-filtered.
4. **M4** — Glide HTVS → SP → XP across the ensemble; ligand-efficiency ranking; pose QC;
   `ligand_strain`; MM-GBSA as a filter (available via Prime) — **not** as truth; Canvas
   clustering for scaffold diversity.
5. **M5** — Desmond MD on the top tier only, ≥3 replicates, GPU queues.
6. **M6** — QikProp; hard liability filters.
7. **M8** — ranking without FEP+; weights renormalised; sensitivity analysis.
8. **M9** — buy and SPR, per §5.

## 5. Pre-registration — fix these numbers BEFORE buying anything

`CLAUDE.md` §3 M9 requires this, and a prospective gate is worthless without it.

| Item | Decide now |
| --- | --- |
| How many compounds purchased | e.g. 50–100, diversity-selected across ≥10 scaffolds |
| **Positive controls** | a UG-rich RNA oligo for surface activity; **rTRD01** if obtainable |
| **Predicted-inactive compounds** | 10–20 deliberately low-ranked purchases. **Without these you cannot compute prospective enrichment and the gate measures nothing.** |
| Hit definition | e.g. dose-responsive, saturable binding with KD < 500 µM, clean in detergent, not superstoichiometric |
| Success criterion | a hit rate stated in advance, and materially above the predicted-inactive rate |
| **Falsification** | what result says this pipeline failed for this target — write it down |
| QC | identity and purity on every purchased compound before testing |

**The predicted-inactives line is the one people skip.** Buying only top-ranked compounds
and finding a 5% hit rate tells you nothing, because you have no idea what the background
rate is. Buying 15 low-ranked compounds alongside converts the campaign from an anecdote
into a measurement of whether your model has any predictive power. It is the cheapest
scientific insurance in the entire project.

## 6. Open

- Confirm SPR access: instrument, who runs it, and whether protein is available or must be
  expressed (constructs 102–269 / 102–260).
- Verify library sizes, versions and academic terms at source before download.
- Confirm whether 4Y00/4Y0F are WT or D169G, if RRM1 is ever revisited.
- Run the pilot (license check-out from a compute node, MM-GBSA and IFD confirmation,
  V100 vs A100 benchmark, Glide throughput) before committing to a library size.
