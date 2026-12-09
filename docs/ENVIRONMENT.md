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

Feature-name keyword counts across the 50 licensed features. **A count is not a verdict** —
see the caveat below.

| Keyword | Features | Reading |
| --- | --- | --- |
| PHASE | 9 | licensed |
| GLIDE | 7 | licensed — the docking funnel is safe |
| CANVAS | 4 | licensed — clustering/diversity selection safe |
| PRIME | 3 | licensed |
| LIGPREP | 2 | licensed |
| EPIK | 2 | licensed |
| DESMOND | 1 | licensed — MD is available |
| SITEMAP | 1 | licensed — site detection is available |
| QIKPROP | 1 | licensed |
| KNIME | 1 | licensed |
| **MXMD** | **0** | **no dedicated feature — mixed-solvent MD cannot be assumed** |
| **FEP** | **0** | **no FEP+ and no absolute-binding FEP** |
| **WATERMAP** | **0** | **no hydration-site analysis** |
| MMGBSA | 0 | ambiguous — Prime MM-GBSA normally draws on PRIME features |
| IFD | 0 | ambiguous — Induced Fit Docking normally draws on Glide + Prime features |

### Caveat: a 0 does not always mean unavailable

Several Schrödinger workflows have **no license feature of their own** and consume the
underlying modules' tokens instead. Prime MM-GBSA on PRIME features and Induced Fit Docking
on Glide + Prime features are the standard examples, and both show 0 here while their
parent modules are licensed. The same *may* be true of MxMD, which is a Desmond-based
workflow.

So the firm conclusions are only these:

- **Certainly available:** Glide (HTVS/SP/XP), Desmond MD, SiteMap, LigPrep, Epik, QikProp,
  Canvas, Phase.
- **Certainly absent:** **FEP+**, **absolute-binding FEP**, **WaterMap** — these are
  standalone licensed products with their own features, and there are none.
- **To be settled by a trivial test job, not by this table:** MxMD, Prime MM-GBSA, IFD.

### Consequences for the pipeline

1. **M5 loses FEP+ entirely.** No relative or absolute binding free energy. This costs less
   than it sounds: `CLAUDE.md` §3 M5 restricts FEP+ to congeneric series with experimental
   benchmarks, and this project has neither. The weighted-score template's 15% FEP+
   criterion must be **removed and the weights renormalised**, not zero-filled.
2. **WaterMap is gone**, so hydration-site reasoning drops out of M5.
3. **The cryptic-pocket plan must be re-planned** if MxMD proves unlicensed — see
   `M0_site_reassessment.md` §3, which assumed it. A fallback built only on licensed
   components is given there.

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
