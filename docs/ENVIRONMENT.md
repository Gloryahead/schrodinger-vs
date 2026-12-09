# Compute environment — verified

Date: 2026-12-09. Everything here was read from the cluster by the user and pasted back;
it is **observed**, not assumed. Nothing has been executed yet.

## Cluster

| Item | Value |
| --- | --- |
| Site | University of Arizona HPC |
| Cluster | **Puma** |
| Node seen | `r5u20n1.puma.hpc.arizona.edu` (login shell; module tree showed 84 entries) |
| Scheduler | SLURM *(assumed from UA Puma; not yet verified)* |
| User groups | `student sharedata clsmith1 schrodinger-lic haining` |
| Allocation / group space | `haining` → `/xdisk/haining/maarowosegbe` |

## Schrödinger

| Item | Value |
| --- | --- |
| **Release of record** | **2025-1** *(module label `2025.1`; confirm against `$SCHRODINGER/version.txt`)* |
| `$SCHRODINGER` | **`/contrib/xiongr/Schrodinger25-1`** |
| Module load | `module load contrib/1.0` **then** `module load xiongr/schrodinger/2025.1` |
| Provenance | **A personal contrib tree under user `xiongr`, not an officially supported UA install** |
| Other versions present | `xiongr/schrodinger/2022.1`, `2024.1`, `2024.1.puma`, `2025.1` |
| License entitlement | group `schrodinger-lic` |
| `SCHROD_LICENSE_FILE` | **empty** — licensing resolves some other way |
| License file seen | `dhbshrodinger2_53001.serverid.lic` (port 53001 implies a license *server*) |
| License check-out | **NOT YET VERIFIED** — entitlement is not proof that this install reaches a working server |

### Components present in this build

Read directly from the install listing:

- **Docking / screening:** `glide` (`glide-v10.6`), `glide_ws`, `vsw`, `wscore`,
  `shape_screen`, `shape_screen_gpu`, **`shape_screen_active_learning`**, `oned_screen`
- **Ligand prep:** `ligprep`, `epik` (`epik-v7.1`), `epikx`, `confgen`, `confgenx`
- **Pharmacophore / cheminformatics:** `phase_*` suite, `canvas-v6.3`
- **Site detection:** **`sitemap`**
- **Cryptic pockets:** **`mxmd`** — mixed-solvent MD
- **MD:** `desmond` (`desmond-v8.1`)
- **Free energy:** `fep_plus`, **`fep_absolute_binding`**, `fep_residue_scanning`,
  `fep_solubility`
- **Rescoring / refinement:** `prime`, `prime_mmgbsa`, `ifd`, `ifd-md`, `ligand_strain`
- **Hydration:** `watermap` (`watermap-v6.2`)
- **ADME:** `qikprop` (`qikprop-v8.3`), `structurebased_adme`
- **Other:** `jaguar`, `macromodel`, `bioluminate`, `covalent_docking`,
  `unbinding_kinetics`, `knime`, `materials`
- **Infrastructure:** `run`, `utilities`, `jobcontrol`, `queues`, `schrodinger.hosts`,
  `licadmin`, `licenses`, `docs`, `version.txt`

**`mxmd` being present matters.** `M0_site_reassessment.md` §3 recommended cryptic-pocket
detection by mixed-solvent MD and flagged it as needing an availability check. It is
installed. The recommended approach is executable on this system.

`covalent_docking` is also present, which keeps option B of `M0_gate_report.md` §7 open.

## Open before any job runs

1. **Confirm the exact release** from `$SCHRODINGER/version.txt` rather than the module
   label.
2. **Prove a license check-out**, with `licadmin`, whose documented options must be read for
   this release before use — no guessed subcommands.
3. **Read `$SCHRODINGER/schrodinger.hosts`** to see how this install talks to SLURM. A
   shared install's hosts file is usually read-only, so expect to need a personal
   `~/.schrodinger/schrodinger.hosts` with the queue settings for the `haining` allocation.
4. **Check token availability** before any batch submission (`CLAUDE.md` §5).
5. **Decide the build.** `2024.1` and `2024.1.puma` exist as separate modules, which implies
   the unsuffixed builds may target another cluster. `2025.1` carries no `.puma` suffix —
   confirm it is actually built for Puma before standardising on it.

## Reproducibility risk — flagged

The install lives in **another user's personal contrib directory**. If `xiongr` leaves or
cleans up, the pipeline breaks mid-project. Mitigations, in order:

1. Ask UA HPC consulting whether an officially supported Schrödinger install exists or can
   be requested.
2. Contact `xiongr` directly — they know which build works on Puma and under what license
   arrangement.
3. Whatever happens, pin the release in `run_manifest.json` for every run, per `CLAUDE.md`
   §5, and record the resolved path `/contrib/xiongr/Schrodinger25-1`.
