# TDP-43 structure-based virtual screening

Structure-based screening against the **TDP-43 RRM2 fragment site**, run with
Schrödinger 2025-1 on the University of Arizona **Puma** cluster.

Campaign design: HTVS → purchase → **SPR** → analogues → retest. The SPR result is the
validation gate, not the docking score.

> **Status: Stage 1 scaffold.** No screening has been run. The M2 docking-validation gate
> cannot be passed retrospectively for this target — there is no small-molecule co-crystal
> of TDP-43 and no verified actives — so validation is *prospective*, via SPR. See
> `docs/M0_gate_report.md` and `docs/M1_screening_design.md`.

---

## Read these first

| Document | What it settles |
| --- | --- |
| `docs/INTAKE.md` | Target, site, resources, what is still open |
| `docs/M0_gate_report.md` | Why the retrospective validation gate fails — the central constraint |
| `docs/M0_site_reassessment.md` | Why the site moved from the NTD to RRM2 |
| `docs/M1_screening_design.md` | **Receptors, library, SPR plan, pre-registration** |
| `docs/ENVIRONMENT.md` | Release, licence, what is and isn't licensed |
| `docs/PIPELINE_ARCHITECTURE.md` | Snakemake vs nf-core; the one-scheduler rule |
| `docs/REVIEW_fus_als_diagram.md` | Audit of the reference pipeline diagram |

## Layout

```
schrodinger-vs/                 <- this repo, on /home (code only)
├── config/
│   ├── config.yaml             <- THE config. Only place that knows any path.
│   └── schrodinger.hosts.template
├── workflow/
│   ├── Snakefile               <- Stage 1
│   └── profiles/slurm/
├── scripts/
└── docs/

/xdisk/haining/maarowosegbe/tdp43-vs/     <- all data, never in git
├── 00_verification/  01_structures/  02_models/     03_prepared/
├── 04_sitemap/       05_grids/       06_library/    07_docking/
└── 08_analysis/      99_logs/        99_scratch/
```

Code and data are bound by exactly one variable: `xdisk_root` in `config/config.yaml`.

## Setup on Puma

```bash
cd /home/u11/maarowosegbe
git clone <your-repo-url> schrodinger-vs
cd schrodinger-vs

module load contrib/1.0
module load xiongr/schrodinger/2025.1

# Existing micromamba env in group space
eval "$(micromamba shell hook -s bash)"
micromamba activate snakemake_env

bash scripts/bootstrap_xdisk.sh     # create the /xdisk tree
bash scripts/fetch_structures.sh    # download 1WF0 and 4BS2 (read-only + checksums)
```

### Personal hosts file (do this before any manual Schrödinger run)

The departmental hosts file at `$SCHRODINGER/schrodinger.hosts` carries
`--account=xiongr`. **Using it charges another group's allocation.**

```bash
mkdir -p ~/.schrodinger
cp config/schrodinger.hosts.template ~/.schrodinger/schrodinger.hosts
# replace <<EMAIL>>; the account is already set to haining
chmod 600 ~/.schrodinger/schrodinger.hosts
```

### Verify flags — required, and enforced

`CLAUDE.md` §0 forbids guessing release-specific flags. The Snakefile refuses to run any
Schrödinger rule until a human has signed off:

```bash
bash scripts/verify_flags.sh            # dump usage from the installed build
# read the dumps; correct every "# VERIFY:" line in workflow/Snakefile
bash scripts/verify_flags.sh --confirm
```

## Running Stage 1

```bash
snakemake --profile workflow/profiles/slurm --dry-run    # always first
snakemake --profile workflow/profiles/slurm
```

Stage 1 is: split the two NMR ensembles into 40 models → prepare each → SiteMap each →
**the site-presence gate**.

**Stage 1 can end the campaign, and that is the point.** If the RRM2 pocket is open in
almost none of the 40 models, the site is not screenable by docking. Finding that out from
free public structures costs days; finding it out after buying compounds costs months.
Stage 2 is written only once Stage 1 passes.

## Scheduling

**Snakemake owns SLURM; Schrödinger runs inside the allocation it is given and submits
nothing further.** Schrödinger's job control is itself a scheduler client, and pointing
both at SLURM produces jobs submitting jobs, doubled walltime settings, and failures
invisible to the workflow manager — the condition `CLAUDE.md` §5 warns about. Rationale and
the trade-off in `docs/PIPELINE_ARCHITECTURE.md` §2.

## Why Snakemake and not nf-core

nf-core is a curated collection of community **bioinformatics** pipelines. There is no
nf-core pipeline for Schrödinger docking, so "using nf-core" here would mean writing a
Nextflow pipeline from scratch with none of the curation that makes nf-core worth
choosing. Snakemake is Python-native (matching `$SCHRODINGER/run`), file-DAG-oriented
(matching a docking funnel), and its `checkpoint` directive handles "how many grids exist
depends on how many models pass the gate". Full reasoning in `docs/PIPELINE_ARCHITECTURE.md` §1.

## Reproducibility

Per `CLAUDE.md` §5, every run records release and build, the resolved `$SCHRODINGER` path,
licence server, SLURM account and partition, input checksums, library version and download
date, git commit, and seeds. Raw downloads are written read-only with SHA-256 checksums.

Naming: `<target>_<module>_<YYYYMMDD>_<runid>`.

## Known constraints

- **No FEP+, no absolute-binding FEP, no WaterMap** — not licensed. The M8 scoring template
  drops its FEP+ criterion and renormalises.
- **MxMD has no licence feature of its own**; it may run on `desmond_gpgpu`. Untested.
- **Desmond is GPU-only** (`desmond_gpgpu`), so all MD goes through the GPU partitions.
- **Licensing is SLM, not FlexLM**, so token headroom cannot be queried. Contention appears
  as job failure, not as a queue wait.
- `licutil -slurmconf` prefixes feature names with `SLM_`. Use `-prefix ""` or every
  feature check fails and looks like a dead licence.
