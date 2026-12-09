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
| **Release of record** | **Schrödinger Suite 2025-1, Build 129** — read from `$SCHRODINGER/version.txt`, verified |
| `$SCHRODINGER` | **`/contrib/xiongr/Schrodinger25-1`** |
| Module load | `module load contrib/1.0` **then** `module load xiongr/schrodinger/2025.1` |
| Provenance | Deployed **for the college/department** (user confirmed, 2026-12-09), hosted under `xiongr`'s contrib path. Not a personal scratch install. |
| Usage model | **Access the install at `/contrib/xiongr/...`, but charge SLURM to your own group account** (user confirmed) |
| Other versions present | `xiongr/schrodinger/2022.1`, `2024.1`, `2024.1.puma`, `2025.1` |
| License entitlement | group `schrodinger-lic` |
| `SCHROD_LICENSE_FILE` | **empty** — licensing resolves some other way |
| License file seen | `dhbshrodinger2_53001.serverid.lic` (port 53001 implies a license *server*) |
| License server | **`*2.pharmacy.arizona.edu`** — a **College of Pharmacy** server (`licadmin debug-sources`; the hostname and port are partly redacted by the tool's own output). Consistent with the departmental deployment. |
| Local entitlements | none — licensing is **server-based only**, so network reachability from a compute node is a real failure mode to test |
| License utilities | `licadmin` has **no** status command. `$SCHRODINGER/utilities/` has **`lictest`**, **`licutil`**, `flexlm_sensor.pl`, `slurm-license-sensor`, `pbs_lic_sensor.pl` |
| Licensing technology | **Schrödinger Licensing (SLM)**, *not* FlexLM. `$SCHRODINGER_LMUTIL` is unset, so `licutil -used` / `-available` / `-list` / `-jobs` (all FlexLM-only) **do not work here**, and neither does `flexlm_sensor.pl`. |
| License features | **50**, all passing `lictest -t` from the Puma login node (2026-12-09) |
| License check-out | **VERIFIED reachable** from the login node. A check-out from a *compute* node is still untested. |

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

## The shared hosts file charges another group — do not use it

`$SCHRODINGER/schrodinger.hosts` was written by `xiongr` for `xiongr`. Its `puma` and
`puma_gpu` entries carry:

```
--account=xiongr --mail-user=xiongr@arizona.edu
```

Submitting through those entries would **charge another group's SLURM allocation** and send
every job notification to them. That is not a configuration detail; it is consuming
somebody else's compute. Use a personal hosts file instead:
`config/schrodinger.hosts.template` in this repo → install to
`~/.schrodinger/schrodinger.hosts`, replacing the account and email placeholders.

Verified from that file (so these are known-good on Puma): queue type `SLURM2.1`;
partitions `standard`, `gpu_standard`, `gpu_windfall`; GPU resource `--gres=gpu:volta:1`
(Tesla V100); walltime ceilings seen as 240 h for `standard` and 24 h for the GPU
partitions. Its first comment reads "Batch submission to ocelote queue", which is stale —
the entries are Puma. Treat the comments as unreliable and the fields as authoritative.

## Licensed capability set (2026-12-09)

Actual feature names matching DESMOND/GLIDE/PRIME, read from the license:

```
combiglide_core_hopping   glide_main               glide_xp_docking
combiglide_main           glide_primex_ligfit      primex_ligprep_epik
desmond_gpgpu             glide_sp_docking         primex_main
glide_core_hopping
```

### **Prime is NOT licensed.** The earlier "PRIME 3" count was wrong.

All three hits were **PrimeX** — `primex_main`, `primex_ligprep_epik`,
`glide_primex_ligfit` — which is the **crystallographic ligand-fitting and X-ray refinement
product**, a different product from **Prime** (protein structure prediction, loop and
side-chain refinement, MM-GBSA). There is **no `prime_main`** among the 50 features. My
keyword grep matched a substring and I reported the result without checking the names; the
names say otherwise.

### Corrected capability set

| Capability | Status | Evidence |
| --- | --- | --- |
| Glide HTVS / SP / XP | **Available** | `glide_main`, `glide_sp_docking`, `glide_xp_docking` |
| Glide core hopping, CombiGlide | Available | `glide_core_hopping`, `combiglide_*` |
| Desmond MD | **Available, GPU only** | `desmond_gpgpu` — **no CPU Desmond feature** |
| SiteMap | Available | 1 feature |
| LigPrep, Epik | Available | 2 each (one of each is the PrimeX-bound variant) |
| QikProp, Canvas, Phase, KNIME | Available | 1 / 4 / 9 / 1 |
| PrimeX | Available | not useful here — X-ray refinement |
| **Prime** | **ABSENT** | no `prime_main` |
| **Prime MM-GBSA** | **ABSENT** (follows from Prime) | `prime_mmgbsa` requires a Prime license |
| **Induced Fit Docking** | **ABSENT** (follows from Prime) | IFD consumes Glide **and Prime** |
| **FEP+ / absolute-binding FEP** | **ABSENT** | no FEP features |
| **WaterMap** | **ABSENT** | no WaterMap features |
| **MxMD** | **Probably absent** | no MXMD feature; may ride `desmond_gpgpu` — settle with a test job |

### Consequences for the pipeline — these are structural

1. **M4 loses MM-GBSA rescoring.** This is not a nice-to-have; it is the standard
   post-docking filter in the `CLAUDE.md` cascade, and the main defence against raw Glide
   score artifacts. Replacements available here: Glide XP with explicit pose inspection,
   `ligand_strain` for strain filtering, ensemble re-docking for pose consistency, and
   Phase/shape scoring as an orthogonal, uncorrelated ranking signal.
2. **M4 loses Induced Fit Docking.** No receptor-flexibility treatment via IFD. Mitigation:
   **ensemble docking** against MD-derived receptor conformers, which the cryptic-pocket
   work produces anyway and which is arguably more transparent.
3. **M1 loses Prime loop and side-chain reconstruction.** The Protein Preparation Wizard's
   missing-loop building uses Prime. Structures with gaps near the site must therefore be
   **selected around, not repaired** — a real constraint on which PDB entries are usable.
4. **M5 loses FEP+ and WaterMap** (see above). Minor here: FEP+ needs a congeneric series
   with experimental benchmarks, which this project does not have.
5. **Desmond is GPU-only**, so all MD runs through `gpu_standard` / `gpu_windfall`, and
   `desmond_gpgpu` token count caps how many replicates run concurrently.

### Scoring must be rebuilt, not patched

The `CLAUDE.md` §3 M8 template allocates **docking 20, MM-GBSA 20, MD stability 15, FEP+ 15,
ADME/CNS 10, omics 10, project-specific 10**. Two of those criteria — **35% of the total** —
cannot be computed here, and omics was already removed from per-compound scoring by
`REVIEW_fus_als_diagram.md` §5. Renormalising the remainder would leave docking score
dominant, which is precisely the failure mode MM-GBSA existed to dampen.

A starting proposal to adapt, **not a recommendation**, using only what is licensed:

| Criterion | Weight | Source |
| --- | --- | --- |
| Glide XP score, ligand-efficiency-normalised | 25 | Glide |
| Pose quality / interaction persistence across the receptor ensemble | 20 | ensemble docking |
| MD pose stability (ligand RMSD, interaction persistence) | 20 | Desmond |
| Ligand strain | 10 | `ligand_strain` |
| Orthogonal shape/pharmacophore agreement | 10 | Phase / shape_screen |
| ADME / CNS MPO | 15 | QikProp |

Hard filters (PAINS, reactives, liabilities) remove compounds rather than down-weighting
them, per `CLAUDE.md` §3 M8, and a sensitivity analysis over these weights is mandatory.

## Gotcha: the `SLM_` prefix (cost us one false alarm)

`licutil -slurmconf` prepends a prefix to every licserver feature name, **defaulting to
`SLM`**. Feature names taken from that output therefore do **not** match the real feature
names, and feeding them to `lictest` fails for every one of them — which looks exactly like
a dead license.

```bash
# WRONG - every feature reports FAIL
"$SCHRODINGER/utilities/licutil" -slurmconf

# RIGHT - real feature names
"$SCHRODINGER/utilities/licutil" -slurmconf -prefix ""
```

Verified 2026-12-09: with the prefix, 50/50 FAIL; without it, **50/50 OK**. Keep the
`-prefix ""` in anything that reads feature names, and remember that an all-features-fail
result means a wrong question before it means a broken license.

## Open before any job runs

1. ~~Confirm the exact release~~ — **done: 2025-1 Build 129.**
2. **Prove a license check-out.** `licadmin` requires a subcommand
   (`usage: licadmin [-h] [-debug] <command> ...`); read `licadmin -h` for this release's
   command list rather than assuming one.
3. **Find your SLURM account** (`sacctmgr -n show assoc user=$USER format=account,partition`)
   and install the personal hosts file.
4. **Check token availability** before any batch submission (`CLAUDE.md` §5).
5. **Decide the build.** `2024.1` and `2024.1.puma` exist as separate modules, which implies
   the unsuffixed builds may target another cluster. `2025.1` carries no `.puma` suffix —
   but its hosts file is written for Puma partitions, which is reassuring and not proof.

## Reproducibility risk — downgraded, not eliminated

**Corrected 2026-12-09:** this install was created **for the college and department**, not
as one user's private copy, so the "it vanishes when that student graduates" scenario is
much less likely than first recorded. The sanctioned usage model is to **use the install at
`/contrib/xiongr/Schrodinger25-1` while charging SLURM to your own group account** — which
is exactly what `config/schrodinger.hosts.template` does.

Residual risk, worth one line of mitigation rather than action now: it still sits on a
contrib path under an individual's name rather than a site-managed software tree, so paths
could move on a reinstall. Per `CLAUDE.md` §5, record the release (**2025-1 Build 129**) and
the resolved path in `run_manifest.json` for every run, so a path change is detectable
rather than silent.
