# M0 Gate Report — TDP-43 (TARDBP), RRM1–RRM2 nucleic-acid groove

Date: 2026-11-16 · Module: M0 (target and site triage) · Pipeline: `CLAUDE.md` §2/§3
Session root: `C:\Users\maarowosegbe\pipelines\schrodinger-vs`

**VERDICT: NO-GO as specified.** The M2 docking-validation gate cannot be run for this
target and site. Neither redocking nor enrichment is possible with what exists publicly
today. Three redesign options are given in §7; one of them needs your decision before any
further module is built.

---

## 1. Inputs

| Input | Value | How established |
| --- | --- | --- |
| Target | TDP-43 / *TARDBP*, UniProt **Q13148** (TADBP_HUMAN), *Homo sapiens* | verified this session (UniProt REST) |
| Site chosen by user | RRM1–RRM2 nucleic-acid-binding groove | user, intake |
| Disease context | ALS / FTLD-TDP | user-implied; **not yet confirmed by user** |
| Known actives supplied by user | **none** | user, intake |
| Schrödinger release | **not supplied** | **OPEN — gating for M1 onward** |
| Compute | UArizona HPC (SLURM); repo `/home/u11/maarowosegbe`, data `/xdisk/haining/maarowosegbe` | user, intake |

No Schrödinger module was run for this report. SiteMap has **not** been executed: this
session has no access to the HPC and no release number. Ligandability in §4 is therefore
assessed from **published structures and published ligand data**, not from a SiteMap run. A
SiteMap run on the HPC would refine §4 but, on the evidence below, is unlikely to overturn
the verdict.

## 2. Target-level evidence (is TDP-43 worth screening?)

| Evidence line | Strength | Note |
| --- | --- | --- |
| Human genetics | **Strong** | *TARDBP* coding mutations cause familial ALS. *Established knowledge, not re-verified at source this session — verify before it appears in a manuscript.* |
| Neuropathology | **Strong** | TDP-43 proteinopathy defines the large majority of ALS cases and a major FTLD subtype. *Established knowledge, not re-verified this session.* |
| Prior pharmacology (direct binders) | **Weak** | See §3. No potent, site-confirmed small molecule exists. |
| Clinical precedent for direct TDP-43 binders | **Absent** | No approved or late-stage drug is known to act by binding the TDP-43 RRMs. *Judgment.* |

**Target-level conclusion: the target is strongly motivated.** The problem is not whether
TDP-43 matters. It is whether this *site* can be screened with a *validatable* method.

## 3. Prior ligands — what actually exists (checked at source this session)

| Compound / set | Reported affinity | Source | Assessment |
| --- | --- | --- | --- |
| **rTRD01** | Kd ≈ **89 µM** (TDP-43 102–269) | ACS Chem. Biol. 2019, `10.1021/acschembio.9b00481`; the Kd figure was read from vendor listings and is **not yet confirmed in the primary paper** | Weak. And it is itself the output of an ~50,000-compound docking campaign, so using it to validate docking is circular. |
| **NMR fragment hits 1–3** | **no Kd reportable** | *Int. J. Mol. Sci.* 2019, 20(13):3230 (PMC6651732), Nshogoza et al. | 890-fragment ChemBridge library → 17 primary hits → 4 → 3 confirmed. They bind mainly **RRM2** (perturbed residues G245, E246, H256, I257, S258), not the RRM1 groove. The authors state the affinities "cannot be robustly estimated"; titrations did not saturate. |
| **EGCG** | binds tandem RRMs, inhibits aggregation | *Sci. Rep.* 2025, `s41598-025-02035-6` | A polyphenol with well-known promiscuity and assay-interference liabilities. Unusable as a docking active. *Judgment.* |
| **nTRD22** | allosteric modulator of RNA binding | acts via the **N-terminal domain**, not the RRMs; University of Arizona publication | Wrong site for this screen, but a local lead worth following up (§7C). |
| Berberrubine, PE859 | computational only | bioRxiv preprint, 2026 | Predictions, not actives. |

### Public database records are mostly mis-annotation — inspected, not assumed

BindingDB reports 51 records for Q13148; the 32 visible were inspected one by one:

- **20 records** carry **JAK1/2/3 and Tyk2 kinase assay descriptions** (patent
  US20260103474) yet are filed under the TDP-43 target. Curation artifact.
- **8 records** are **PIKfyve** inhibitors (apilimod and analogues) measured in a PIKfyve
  biochemical assay against a PIKfyve/TDP-43 construct. The target there is PIKfyve.
- **2 records** read "Inhibition of TDP-43 binding to RNA, IC50 100 nM" (CHEMBL4635203,
  CHEMBL4647070) and trace to DOI `10.1016/j.bmcl.2019.126942`, which is **Brown, Shorter &
  Wobst (2020), a review article**, not a primary assay paper. A potency value sourced to a
  review is not a usable active.
- **2 records** are Kd values from a **45-minute kinobead pull-down** (chemoproteomics),
  which reports proteome-wide binding, not RRM-groove occupancy.

**Net: zero verified, potent, site-confirmed actives at the RRM1–RRM2 groove.** Anyone who
pulls "TDP-43 actives" straight from ChEMBL or BindingDB and computes an enrichment will be
enriching for JAK and PIKfyve inhibitors without noticing.

## 4. Ligandability of the RRM1–RRM2 groove

| Factor | Finding | Source |
| --- | --- | --- |
| Structure of the site | **4BS2** — solution **NMR**, tandem RRMs 102–269 **+ 12-nt UG-rich RNA** (5'-GUGUGAAUGAAU-3'), Lukavsky et al., *NSMB* 2013, `10.1038/nsmb.2698`. **No small-molecule ligand.** | verified this session (RCSB) |
| | **4IUF** — X-ray **2.75 Å**, RRM1 only (103–179) + 9-nt ssDNA, Kuo et al., *NAR* 2014, `10.1093/nar/gkt1407`. **No small-molecule ligand.** | verified this session (RCSB) |
| | **4Y00** (X-ray, 3.00 Å) and **4Y0F** (X-ray, 2.65 Å), residues 101–191 — RRM1 region | verified this session (UniProt PDB cross-references) |
| Small-molecule co-crystal anywhere in TDP-43 | **none found** across the 44 PDB entries cross-referenced from Q13148 | verified this session |
| Pocket shape | The RNA-recognition surface is **shallow** — the NMR fragment-screening authors give exactly this as the reason conventional HTS is difficult | verified this session |
| Site chemistry | An extended, solvent-exposed, positively charged nucleic-acid-binding surface spanning two domains, with the groove occupied by nucleic acid in every available structure | *judgment*, from the structures above |
| Domain arrangement | The tandem-RRM arrangement in 4BS2 is the **RNA-bound** form; the RNA-free form is flexible | *judgment* — the best model of the site is a complex whose ligand we would have to delete |
| Best structure is NMR | 4BS2 is an NMR ensemble, not a crystal structure, so there is no electron density, no B-factors and no single defined receptor geometry for grid generation | verified this session |

**This is a hard-target class under `CLAUDE.md` §3 M0: a flat nucleic-acid-binding
surface.** Expected success for conventional drug-like virtual screening is low. I am not
going to soften that.

## 5. The gate itself — why M2 fails

| M2 requirement (`CLAUDE.md` §3) | Status |
| --- | --- |
| **Redocking** of a co-crystallised ligand, heavy-atom RMSD ≤ 2 Å | **IMPOSSIBLE.** No small-molecule-bound TDP-43 structure exists anywhere in the PDB. There is nothing to redock. |
| **Cross-docking** between available structures | Not meaningful without a small-molecule ligand. |
| **Enrichment** (ROC-AUC, EF1%, BEDROC) against property-matched decoys | **IMPOSSIBLE.** Requires diverse, verified actives with potency data. There are none (§3). |
| Dataset-bias check ("don't claim strong enrichment from 3 actives") | Moot — the usable count is zero, and the strongest candidate is 89 µM and derived from docking itself. |

Running an HTVS→SP→XP funnel here would produce a ranked list with **no measurable ability
to distinguish a true binder from a decoy, and no way to find out**. Under `CLAUDE.md` §0
("Gates are binding") the pipeline stops here.

## 6. Counts (in → out)

| Quantity | In | Out | Note |
| --- | --- | --- | --- |
| Candidate targets | 1 | 1 | TDP-43 passes on target-level evidence |
| Candidate sites considered | 3 | 1 | RRM groove (chosen), LCD/fibril, NTD |
| PDB entries cross-referenced from Q13148 | 44 | 4 | relevant to this site: 4BS2, 4IUF, 4Y00, 4Y0F |
| Small-molecule co-crystals at the site | 44 screened | **0** | — |
| Public bioactivity records for Q13148 (BindingDB) | 51 found, 32 inspected | **0 usable** | 20 JAK, 8 PIKfyve, 2 from a review, 2 kinobead |
| Usable actives for an M2 enrichment set | — | **0** | **gate fails** |
| Schrödinger jobs run | 0 | 0 | none launched; none costed |

## 7. Options — pipeline is held until you choose

**A. Validate the method instead of the target.** Benchmark the Glide setup on *other*
RRM-family / nucleic-acid-binding proteins that do have small-molecule co-crystals and
known actives; prove the method works on that structural class; then apply it to TDP-43 as
an explicitly unvalidated, hypothesis-generating screen whose real gate is the M9
experimental plan. Honest and publishable. Hit rate should still be assumed low. Cost: a
benchmark set has to be assembled and every member verified first.

**B. Change the modality to fit a shallow pocket.** Fragment-based screening is what the
one real experimental campaign against this site used, and its confirmed fragments bind
**RRM2**. A fragment approach fits the pocket's physics far better than drug-like HTVS, and
it needs an in-house biophysical method (NMR, SPR or DSF) to be worth anything. Covalent
docking is a second possibility if TDP-43's RRM cysteines are a credible handle — *that
needs verification at source before anyone relies on it.*

**C. Change the site, and ask locally first.** The NTD has a published allosteric modulator
of RNA binding (**nTRD22**), and that work appears to come from the **University of
Arizona**. If that group is reachable from your department, you may have access to
unpublished actives and assay data — which would by itself turn a failed M2 gate into a
passable one. This is the cheapest route to a validatable pipeline, and I would ask the
question before spending any compute.

I do **not** recommend proceeding with conventional drug-like HTVS→SP→XP against the
RNA-bound RRM groove as specified.

## 8. Caveats and limits of this report

- SiteMap, Glide and every other Schrödinger module remain **unrun**. No release number has
  been supplied, so no module name, utility or command-line flag appearing in any later
  document in this repo is to be trusted until it is checked against the documentation for
  your installed release.
- Every affinity, PDB entry and database record in §3–§4 was checked at the cited source on
  the date above. The rTRD01 Kd (89 µM) came from vendor listings and **still needs
  confirmation in the ACS Chem. Biol. primary paper**.
- The genetics and neuropathology claims in §2 are established background knowledge and
  were **not re-verified at source this session**.
- BindingDB showed 32 of 51 records; the remaining ~19 were not inspected. Given the
  pattern across the 32, this is unlikely to change the conclusion, but it is not
  exhaustive.
- Absence of a small-molecule co-crystal is evidence about the public record, not proof
  that no binder exists.
- Intake is still incomplete: goal, timeline, available assays, CNS confirmation and the
  Schrödinger release are all open (`docs/INTAKE.md`).
