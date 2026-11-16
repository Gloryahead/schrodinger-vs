# M0 Addendum — the local TDP-43 chemistry, verified

Date: 2026-11-16 · Follows the decision on `M0_gate_report.md` §7, option **C** (ask the
local group). Everything below was checked at source this session unless tagged otherwise.

---

## 0. Correction to the M0 report

`M0_gate_report.md` §7C said the nTRD22 work "appears to come from the University of
Arizona" and suggested the group might be "down the hall". **The first half is right; the
second is wrong.** The lab that did this work has left Arizona:

| Person | Role in the TDP-43 work | Where they are now |
| --- | --- | --- |
| **May Khanna** | PI; senior author on both compound papers; first-named inventor | **University of Florida**, Associate Professor & Assistant Dean of Innovation and Entrepreneurship, Pharmacology–Therapeutics. UA → NYU (College of Dentistry, Molecular Pathobiology, 2022) → UF. Her UF lab page still lists TDP-43 in-silico drug discovery. |
| **Rajesh Khanna** | co-author (2019 RRM paper; 2025 paper) | Also at **University of Florida** *(inferred from co-authorship pattern — confirm)* |
| **David D. Scott** | co-author on both compound papers; **first author of the 2025 paper**; UA PhD 2022 | Still active in the collaboration; current institution **not established this session** |
| **Vijay Gokhale** | co-author; inventor; computational/med-chem | UA BIO5 historically; **current status not confirmed** (his UA experts page 404s) |
| **Vlad Kumirov** | co-author, 2025 *Protein Science* paper | **University of Arizona** NMR — *the clearest remaining on-campus link* |
| **Samantha Perez-Miller** | co-author, 2019 and 2025 papers | current institution **not established this session** |

So this is no longer "ask the person down the hall." It is a **warm institutional ask** —
see §3, which is still worth making, for a reason that only emerged on checking.

## 1. The decisive find: the IP is Arizona's

**US20230250094A1** / **WO2022015997A2** — *Small molecule inhibitors of TDP-43 activity
and uses thereof*.

| Field | Value |
| --- | --- |
| Assignee | **Arizona Board of Regents on behalf of the University of Arizona** (assignment recorded 2023-01-17) |
| Inventors | May Khanna, Vijay Gokhale, Liberty Francois-Moutal, David Scott, Haley Williams, Judith Tello, Niloufar Mollasalehi |
| Priority | 2020-07-15 (US provisional 63/052,163) · Filed 2021-07-15 · Published 2023-08-10 |
| Status | **Pending** |

**You work at the institution that owns this.** The underlying screening data, compound
series and assay records are UA property, which makes the request in §3 an internal one,
routed through **Tech Launch Arizona** as well as the inventors. That is a much stronger
position than emailing a departed PI cold, and it is the single best reason to pursue this
option.

## 2. What the local chemistry actually is (and how weak it is)

| Compound | Site | Affinity / potency | Assay | Source |
| --- | --- | --- | --- | --- |
| **nTRD22** | **NTD** pocket defined by **S48, A66, N70** | **Kd 145 ± 3 µM** (TDP-43 1–260) | microscale thermophoresis | patent FIG. 3C |
| nTRD22 | — | **IC50 ≈ 100 µM** disrupting TDP-43 binding to UG6 RNA | ALPHA assay | patent FIG. 5 |
| nTRD22 | — | dose-dependent drop in TDP-43-EGFP, 5–100 µM, no EC50 | rat primary cortical neurons | patent FIG. 6 |
| nTRD22 | — | improved climbing at 50 µM | *Drosophila* ALS model | patent FIG. 7/11 |
| **rTRD01** | RRM1/RRM2 | **Kd ≈ 89 µM** (TDP-43 102–269) | *vendor-reported; still unconfirmed in the ACS Chem. Biol. 2019 primary paper* | §3 of the M0 report |

**A series exists.** The patent describes STD-NMR screening of docked compounds designated
**nTRD09–nTRD28** — roughly twenty analogues with screening outcomes. Claim 4 names
**N-(2-(3-hydroxypiperidin-1-yl)ethyl)-5-((3-(trifluoromethyl)phenoxy)methyl)isoxazole-3-carboxamide**
(nTRD22) and depicts further compounds **as structure images only**, which cannot be
extracted from the patent text. Getting machine-readable structures therefore means either
reading the patent figures by hand or — far better — asking the inventors for the table.

**Read this honestly: these are ~100 µM compounds.** They are tool-compound grade. An
enrichment set built from them validates the claim "this setup can recover weak binders of
this chemotype", not "this setup finds drug-like TDP-43 inhibitors". That is a real and
publishable claim, and it is enormously better than the zero we had, but it is not a potent
reference series and the M2 thresholds must be set accordingly.

## 3. What UA still has on campus

The 2025 paper — **Scott, Jena, Rajaram, Ang, Perez-Miller, Kumirov, R. Khanna, M. Khanna,
"Identifying interactions between TDP-43's N-terminal and RNA-binding domains",
*Protein Science* 34(10):e70295, `10.1002/pro.70295`** — shows the capability set that
matters for M9 is still in use, with a UA co-author:

- working **TDP-43 constructs 1–260 and 102–260**, expressed and ¹⁵N-labelled
- **2D [¹H,¹⁵N] HSQC-NMR** and **CPMG NMR**
- **microscale thermophoresis (MST)** for RNA and ligand titrations
- an **ALPHA assay** for TDP-43/UG6 RNA binding (from the patent)

That is precisely the orthogonal-assay cascade M9 needs, and it already exists for this
target. If any of it is reachable at UA, the experimental half of this pipeline is solved.

## 4. This should change the site

The M0 report triaged the **RRM1–RRM2 groove** because that is what was chosen at intake.
The local evidence points somewhere better:

| | RRM1–RRM2 groove | **NTD pocket (S48/A66/N70)** |
| --- | --- | --- |
| Best receptor structure | **4BS2, solution NMR ensemble**, groove filled with RNA | **5MDI, X-ray 2.10 Å** (res. 2–80); also **6T4B, X-ray 2.55 Å** |
| Pocket shape | shallow, flat, RNA-covered | a **defined pocket with named residues** from the patent claims |
| Local compound series | rTRD01 only (89 µM, docking-derived, circular) | **nTRD09–28**, ~20 analogues with screening outcomes |
| Local assay data | thin | **MST Kd, ALPHA IC50, neuronal and fly data** |
| M2 redocking | impossible — no co-crystal | still impossible — no co-crystal either |
| M2 enrichment | impossible | **possible if the series and its non-binders are released** |

A 2.10 Å crystal structure and a ~20-compound series with experimental outcomes is a
materially better starting point than an NMR ensemble with nothing. **I recommend moving
the screen to the NTD pocket**, conditional on §5.

Note what does *not* change: there is still **no small-molecule co-crystal of TDP-43
anywhere in the PDB**, so the redocking half of M2 remains impossible at either site. The
gate would be passed on enrichment alone, with that limitation stated in every report.

## 5. The two things that decide whether this works

1. **Do the non-binders exist in retrievable form?** The actives matter less than the
   compounds from the same STD-NMR screen that **did not** bind. Experimental inactives
   from one campaign are worth more than any property-matched decoy set, because they
   remove the decoy-bias problem that `CLAUDE.md` §3 M2 warns about. If the inventors kept
   that list, the M2 gate becomes genuinely strong. If only the ~20 nTRD actives survive,
   enrichment rests on one chemotype and `CLAUDE.md`'s own rule — don't claim strong
   enrichment from a handful of actives, clustered in one scaffold — applies against us.
2. **Can we get the ~50,000-compound docking set they used?** Both campaigns docked about
   50,000 compounds. That set, plus the hit/non-hit outcomes, is a ready-made retrospective
   benchmark.

## 6. Status

**M0 gate remains FAILED and the pipeline remains held.** Nothing in this addendum passes
M2 on its own; it identifies a credible route to passing it and a specific, verified place
to ask. The request is drafted in `REQUEST_local_group.md`. No Schrödinger module has been
run and no release number has been supplied.

## 7. Caveats

- The nTRD22 Kd (145 µM) and ALPHA IC50 (~100 µM) are **as stated in the patent
  application**, which is a pending filing and not peer review. Confirm against the
  *ACS Chem. Biol.* 2020 paper (`10.1021/acschembio.0c00494`) before use.
- Current institutions for Scott, Gokhale and Perez-Miller were **not established**;
  Gokhale's UA experts page returned 404, which is not evidence he has left.
- R. Khanna's UF affiliation is **inferred from co-authorship**, not verified.
- The UA dissertation records (handles `10150/665652`, D.D. Scott, 2022, advisor of record
  **John Streicher**; and `10150/633221`, likely R.A.H. Felemban, 2019, advisor **Todd
  Vanderah**) returned **HTTP 403** to automated retrieval. Their details come from search
  summaries and **are not source-verified**. You can open them in a browser; they are the
  most likely public home of the full compound tables.
- Claim 4's additional structures exist only as images in the patent and were not read.
