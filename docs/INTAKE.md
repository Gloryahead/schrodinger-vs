# Intake — TDP-43 structure-based virtual screening

Started 2026-11-16. Items follow `CLAUDE.md` §1. Status: **partially complete** — the
three gating items are answered, four secondary items remain open.

| Item | Answer | Status |
| --- | --- | --- |
| Target name | TDP-43, gene *TARDBP*, UniProt **Q13148** (TADBP_HUMAN) | verified this session |
| Class | Protein — nucleic-acid-binding; multidomain, partly intrinsically disordered | verified (structures) |
| Species | *Homo sapiens* (taxon 9606) | verified this session |
| Disease context | ALS / FTLD-TDP | assumed — **confirm** |
| Protein vs RNA target | Protein | given |
| **Site** | **RRM1–RRM2 groove** (chosen at intake); move to the **NTD pocket** now recommended — addendum §4 | **answered; re-decision pending** |
| **Known actives + potency + source** | **None held by user; none usable found publicly** | **answered — gate fails, see M0 §3** |
| Known inactives / decoys | none | moot while there are no actives |
| Structure sources | 4BS2 (NMR, tandem RRMs + UG-rich RNA), 4IUF (X-ray 2.75 Å, RRM1 + ssDNA), 4Y00 (3.00 Å), 4Y0F (2.65 Å). No small-molecule co-crystal exists. | verified this session |
| Goal (hit discovery / repurposing / hit-to-lead / selectivity) | not stated | **OPEN** |
| Compute resources (CPU, GPU, license tokens, queue limits) | UArizona HPC, SLURM | partial — queue/token limits **OPEN** |
| Where Schrödinger runs | HPC | given |
| **Installed Schrödinger release** | **2025-1** at `/contrib/xiongr/Schrodinger25-1` on Puma — see `ENVIRONMENT.md` | **ANSWERED 2026-12-09**; license check-out still unverified |
| Timeline | not stated | **OPEN** |
| Available follow-up assays | not stated | **OPEN — decides whether M9 is real** |
| CNS relevance | Yes (ALS/FTD), so CNS MPO and PSA filters apply | assumed — confirm |

## Directory layout (decided by user, 2026-11-16)

| What | Where |
| --- | --- |
| Git repo (code, configs, docs, job scripts) | `/home/u11/maarowosegbe/` — cloned from this repo |
| Downloads, inputs, intermediates, outputs, trajectories | a directory under `/xdisk/haining/maarowosegbe/` |

Rationale: `/home` is small and backed up and suits version-controlled text; `/xdisk` is
the large scratch-style space for structures, libraries, Glide outputs and MD trajectories.
No data files are to be committed to the repo. The two are bound by a single configurable
path variable so nothing hard-codes `/xdisk`.

**Not yet built**, because the M0 gate failed first.

## Working-environment note (verified this session)

This Claude session runs on the user's **Windows 11 laptop**, working directory
`C:\Users\maarowosegbe\pipelines\schrodinger-vs`. There is no `~/.ssh` directory and no SSH
config on this machine, so `/xdisk/haining/maarowosegbe` and `/home/u11/maarowosegbe` are
**not reachable from this session**. Work is authored here and reaches the HPC by the user
cloning this repo on the cluster. No job has been submitted and no credential has been
touched.

## Gating items — where they stand

1. **Known actives → FAILED.** No actives held by the user, and nothing usable in the
   public record. Full evidence in `M0_gate_report.md` §3. This is what stops the pipeline.
2. **Schrödinger release → STILL OPEN.** No module name, utility or command-line flag will
   be written into this repo before the release number is known and checked against that
   release's documentation.
3. **Site → ANSWERED** (RRM1–RRM2 groove), and triaged in `M0_gate_report.md` §4.

## Decision log

- **2026-11-16 — M0 §7 option C chosen** by the user: approach the local group for actives.
  Findings in `M0_addendum_local_leads.md`. The Khanna lab has **left Arizona** (now
  University of Florida), but patent **US20230250094A1 is assigned to the Arizona Board of
  Regents**, so part of the request is internal. Drafts in `REQUEST_local_group.md`;
  **nothing has been sent.**
- Consequence now pending: the addendum recommends **moving the site from the RRM1–RRM2
  groove to the NTD pocket (S48/A66/N70)**, which has a 2.10 Å crystal structure (5MDI) and
  a ~20-compound series behind it. **Not yet decided by the user.**

## Next intake questions

- Move the site to the NTD pocket, or stay at the RRM groove?
- Schrödinger release number, and `module avail` output on the cluster.
- What experimental assays you can actually get run, and by whom.
- Goal and timeline.
