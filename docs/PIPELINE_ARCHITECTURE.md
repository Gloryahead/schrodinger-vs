# Pipeline architecture — decisions and why

Date: 2026-12-09.

---

## 1. Workflow manager: **Snakemake**, not nf-core

**nf-core is not applicable here, and it is worth being precise about why.** nf-core is a
curated collection of *community bioinformatics* pipelines — RNA-seq, variant calling,
single-cell — together with the standards and tooling around them. There is no nf-core
pipeline for Schrödinger structure-based screening. Choosing "nf-core" for this project
would mean writing a Nextflow pipeline from scratch and gaining none of the curation,
testing or community modules that make nf-core worth using. It would be Nextflow wearing a
name it had not earned.

Nextflow itself would be a reasonable choice. Snakemake is a better fit here:

| | Reason |
| --- | --- |
| Python-native | The Schrödinger Python API (`$SCHRODINGER/run`) is Python; analysis is Python |
| File-driven DAG | Maps cleanly onto a docking funnel, where each stage is "these files → those files" |
| Lightweight | No JVM, no separate runtime; runs from a conda env in `/home` |
| Checkpoints | Snakemake's `checkpoint` directive handles "the number of grids depends on how many models pass the site screen", which is exactly our Stage 1 gate |

If the group already standardises on Nextflow, switch — the architecture below is unchanged.

## 2. The scheduler problem — **one scheduler, not two**

This is the most important design decision in the repo, and it is easy to get wrong.

**Schrödinger's job control is itself a scheduler client.** The `schrodinger.hosts` file
tells it to submit SLURM jobs on your behalf, and that is how most Schrödinger HPC
documentation expects you to run. Snakemake is also a scheduler client. Point both at SLURM
and you get:

- jobs submitting jobs, with Snakemake unable to see the real resource use,
- walltime and account settings applied twice, inconsistently,
- failures that are invisible to Snakemake because the inner job failed after the outer one
  reported success,
- and precisely the condition `CLAUDE.md` §5 warns about: *"avoid two schedulers competing
  for the same resources."*

### The decision

**Snakemake owns SLURM. Schrödinger runs inside the allocation it is given.**

Each Snakemake rule requests its own SLURM allocation. Inside that allocation, Schrödinger
tools run with a host setting that keeps work on the allocated node rather than submitting
anything further. Glide subjob parallelism uses the cores Snakemake already asked for.

```
Snakemake  ──submits──>  SLURM job (N cores / 1 GPU)
                              └── runs: $SCHRODINGER/<tool> ... -HOST localhost:N
                                        (no further submission)
```

**Consequence to accept honestly:** this gives up Schrödinger's multi-node subjob
distribution. For a single-target screen of a few million compounds, splitting the library
across many single-node array jobs is simpler, more transparent and easier to restart than
multi-node job control — and Snakemake does the splitting natively. If the campaign later
needs multi-node distribution, the alternative is to let Schrödinger's job control own SLURM
and reduce Snakemake to a dependency tracker on the submit host. Do not mix the two.

**Where the hosts file still matters:** interactive and manual runs. `config/schrodinger.hosts.template`
stays useful for work driven by hand from a login shell, and its `--account` settings remain
the guard against charging another group.

## 3. Repo on `/home`, data on `/xdisk`

| | Path | Holds |
| --- | --- | --- |
| Code | `/home/u11/maarowosegbe/schrodinger-vs` | git checkout: configs, Snakefile, scripts, docs |
| Data | `/xdisk/haining/maarowosegbe/tdp43-vs` | downloads, inputs, intermediates, outputs, trajectories |

Nothing binds them but **one variable**, `xdisk_root` in `config/config.yaml`. No path to
`/xdisk` is hard-coded anywhere else, so the project relocates by editing one line.

`.gitignore` keeps data out of the repo. Structures, libraries, poses and trajectories are
large, regenerable and do not belong in version control; the manifests that describe them
do.

## 4. Build Stage 1 only, for now

The Snakefile implements **Stage 1: structures → site-presence gate** and stops there.

That is deliberate, and it follows `CLAUDE.md` §0: *gates are binding*. The site-presence
screen over the 40 NMR models can return "the RRM2 pocket is open in almost no model", which
would mean this site is not screenable by docking and the campaign stops. Building the HTVS,
MM-GBSA and clustering machinery before that question is answered risks engineering a
funnel for a site that does not exist.

Stage 2 onward is specified in `M1_screening_design.md` and gets implemented when Stage 1
passes.

## 5. No Schrödinger flag is written before it is verified

`CLAUDE.md` §0 forbids guessing release-specific flags. The repo enforces this mechanically
rather than by good intentions:

- `scripts/verify_flags.sh` dumps the usage text for every tool the pipeline calls, from the
  installed 2025-1 build, into `$XDISK/00_verification/`.
- The Snakefile requires the sentinel `$XDISK/00_verification/VERIFIED` before any rule that
  invokes a Schrödinger tool will run.
- Command lines in the Snakefile carrying a `# VERIFY:` comment are **proposed, not
  confirmed**, and are to be checked against that usage output before first use.

This turns a rule you have to remember into one the pipeline will not let you skip.
