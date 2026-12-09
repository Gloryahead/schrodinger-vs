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

The other 40 features:

```
adme_perm        canvas_shared    jaguar_qsite     phase_dbsearch   phase_selectivity  psp_rb
autoqsar_main    epik_main        knime_main       phase_feature    psp_bb             psp_ska
canvas_elements  ffld_opls_main   ligprep_main     phase_fqsar      psp_fr             psp_ssp
canvas_full      impact_main      maestro_main     phase_partition  psp_plop           psp_sta
canvas_main      jaguar_main      mmlibs           phase_qsar       psp_plop_membrane  psp_sta_gpcr
                 jaguar_pka       mmod_confgen     phase_scoring
                                  mmod_macromodel
                                  mmod_mbae
                                  phase_core_hopping
                                  phase_dbcreate
                                  qikprop_main
                                  shape_screen
                                  sitemap_main
```

### Correction: **Prime IS licensed** — as the `psp_*` family

An earlier version of this file concluded Prime was absent. That was wrong, twice over:
first a keyword count matched **PrimeX** (`primex_*`, the X-ray refinement product) and was
read as Prime; then the conclusion "no Prime" was drawn from a grep over a *filtered subset*
of the features rather than all 50.

Prime's license features are named for its internal name, **PSP** (Prime Structure
Prediction): `psp_plop` (PLOP, the loop-prediction engine), `psp_plop_membrane`, `psp_fr`,
`psp_rb`, `psp_bb`, `psp_ssp`, `psp_ska`, `psp_sta`, `psp_sta_gpcr`. The install directory
`psp-v7.9` is the same product. Confirmed behaviourally: `$SCHRODINGER/prime_mmgbsa -h`
returns usage and exit 0.

*Caveat: printing usage does not by itself prove a license check-out, since many tools emit
usage before licensing. The `psp_*` features are the real evidence; a trivial MM-GBSA job
on one complex is the definitive test.*

*The mapping of individual `psp_*` features to Prime sub-capabilities beyond `psp_plop` is
inferred from naming and is **not verified**.*

### Capability set (from all 50 features)

| Capability | Status | Evidence |
| --- | --- | --- |
| Glide HTVS / SP / XP | **Available** | `glide_main`, `glide_sp_docking`, `glide_xp_docking`, `impact_main` |
| Glide core hopping, CombiGlide | Available | `glide_core_hopping`, `combiglide_*` |
| **Prime** | **Available** | `psp_*` family |
| **Prime MM-GBSA** | **Available** | `prime_mmgbsa` runs; Prime licensed |
| **Prime loop / side-chain refinement (M1)** | **Available** | `psp_plop` |
| **Induced Fit Docking** | **Expected available** | needs Glide + Prime, both licensed — confirm with a test job |
| Desmond MD | **Available, GPU only** | `desmond_gpgpu` — **no CPU Desmond feature** |
| SiteMap | Available | `sitemap_main` |
| LigPrep, Epik | Available | `ligprep_main`, `epik_main` |
| QikProp, structure-based ADME | Available | `qikprop_main`, `adme_perm` |
| Canvas, Phase, shape screening | Available | `canvas_*`, `phase_*`, `shape_screen` |
| MacroModel, ConfGen | Available | `mmod_macromodel`, `mmod_confgen`, `mmod_mbae` |
| **Jaguar (QM), pKa, QSite (QM/MM)** | **Available** | `jaguar_main`, `jaguar_pka`, `jaguar_qsite` |
| AutoQSAR | Available | `autoqsar_main` |
| OPLS force field | Available | `ffld_opls_main` |
| PrimeX | Available | X-ray refinement; not needed here |
| **FEP+ / absolute-binding FEP** | **ABSENT** | no FEP feature anywhere in the 50 |
| **WaterMap** | **ABSENT** | no WaterMap feature anywhere in the 50 |
| **MxMD** | **No dedicated feature** | may run on `desmond_gpgpu`; settle with a test job |
| Covalent docking | No dedicated feature | may run on Glide features; test if needed |

### Consequences for the pipeline

The `CLAUDE.md` cascade is **intact**: prepare (Prime-backed), dock (Glide HTVS→SP→XP),
rescore (MM-GBSA), refine (IFD, pending confirmation), simulate (Desmond), filter (QikProp),
cluster (Canvas). The M8 scoring template needs **no structural rebuild** — only the FEP+
criterion is removed and its weight renormalised across the rest, with omics already moved
to target level per `REVIEW_fus_als_diagram.md` §5.

What is genuinely lost, confirmed across all 50 features:

1. **FEP+ and absolute-binding FEP.** Minor here — FEP+ requires a congeneric series with
   experimental benchmarks, and this project has neither.
2. **WaterMap**, so hydration-site thermodynamics drops out of M5. It was a supporting
   analysis, not a ranking score.
3. **MxMD has no feature of its own.** Still possibly runnable on `desmond_gpgpu`. The
   licensed-only fallback in `M0_site_reassessment.md` §3 stands either way.

Genuine constraint worth keeping in view: **Desmond is GPU-only**, so all MD goes through
`gpu_standard` / `gpu_windfall` and the `desmond_gpgpu` token count caps concurrent
replicates — which matters directly for the ≥3-replicate requirement.

**Unexpected capability worth noting:** `jaguar_main`, `jaguar_pka` and `jaguar_qsite` mean
quantum mechanics is available — useful for ligand strain, charge derivation and
protonation-state questions, and a credible partial substitute for some of what MM-GBSA and
WaterMap would have provided.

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
