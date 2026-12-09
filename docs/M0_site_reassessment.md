# M0 Site Re-assessment — after reading the dissertation

Date: 2026-12-09 · Supersedes the site recommendation in `M0_addendum_local_leads.md` §4.
Source: excerpts from the UA dissertation, supplied by the user.

---

## 1. Correction to my own recommendation

`M0_addendum_local_leads.md` §4 recommended **moving the screen to the NTD pocket
(S48/A66/N70)**, on the strength of a 2.10 Å crystal structure (5MDI) and a ~20-compound
series. The dissertation text makes two of those arguments collapse.

**In the investigators' own words:**

> "Neither X-ray (5mdi) nor NMR structures (2n4p) of TDP-43 reveal any obvious surface
> pocket(s) or large cleft(s) capable of accommodating small molecules."

And the pocket they went on to use was not found in a structure — it was **produced by
SiteMap**, and SiteMap gave **two different answers on two structures of the same domain**:

| Input structure | SiteMap site | Status |
| --- | --- | --- |
| **2N4P** (NMR) | **S48, A66, N70** | This is the site the nTRD series was docked against, and the site claimed in US20230250094A1 |
| **5MDI** (X-ray, 2.10 Å) | **Y43, L56, D65** | A *different* site. No compound series exists against it. |

**Two things follow, and both cut against my advice.**

1. **The site is not robust.** A pocket that relocates when you swap one conformer of the
   same domain for another is substantially a property of the input model, not of the
   protein. This is the standard signature of a marginal site. It does not mean no site
   exists; it means neither answer can be trusted on its own.
2. **My "better structure" argument pointed at the wrong site.** I recommended the NTD
   partly because 5MDI is a 2.10 Å crystal structure. But the compounds, the patent claim
   and all the assay data sit on the **NMR-derived** site. The crystal structure I was
   praising supports a *different* pocket that has no chemistry behind it. You cannot have
   both the better receptor and the compound series.

A Kd of 145 µM is exactly what a site like this predicts. The weak affinity, the absent
cleft and the structure-dependent SiteMap result are one finding, not three.

## 2. Where the sites actually stand

Every proposed TDP-43 site, ranked by **how the site was located** — which matters more
than how good the structure is:

| Site | How located | Evidence class | Chemistry | Verdict |
| --- | --- | --- | --- | --- |
| **RRM2: G245, E246, H256, I257, S258** | **Experimentally** — chemical-shift perturbations on real ¹⁵N-labelled protein, 3 confirmed fragments from 890 | **Observed binding** | fragments, no obtainable Kd | **The only site on TDP-43 located by experiment rather than by prediction** |
| NTD: S48, A66, N70 | SiteMap on the 2N4P NMR structure | prediction, + downstream STD-NMR/MST confirmation of binders | nTRD09–28, Kd 145 µM | Real compounds, marginal site, inside UA patent claim |
| NTD: Y43, L56, D65 | SiteMap on the 5MDI crystal structure | prediction only | **none** | Better structure, no chemistry. Weakest option. |
| RRM1–RRM2 groove | known biology (RNA binding) | the groove is real; its *druggability* is not | rTRD01, 89 µM, docking-derived | Shallow, RNA-covered, NMR ensemble only |

**Recommendation: target RRM2 at the fragment site.** It is the only place on this protein
where someone has observed a small molecule binding, rather than predicted that one could.
Points 2–4 are all predictions of a pocket; point 1 is a measurement of binding. Given a
protein whose investigators say outright that it has no obvious cleft anywhere, that
distinction should decide this.

The cost of that choice is honest: the fragments have no reportable affinity, so they
support a *weak* M2 enrichment set at best, and fragment work needs biophysics you must
confirm you have.

## 3. The methodological answer: stop picking from static structures

The second dissertation excerpt shows they already built the right tool and used it for
something else:

> "We compared the top 5 structures predicted by AF2 … These models were aligned to the
> RNA-bound structure of TDP-43 (PDB ID: 4bs2), as well as to seven structures derived from
> the MD simulation (named MD_01 through MD_07)."

For a protein with no pocket in any deposited structure, the defensible approach is not to
choose between two SiteMap answers. It is to ask whether a **cryptic pocket** opens and
persists across a conformational ensemble:

1. Run MD on the NTD and on the tandem RRMs (replicates, as `CLAUDE.md` §3 M5 requires).
2. Run SiteMap across the ensemble frames, not on one conformer.
3. Keep only sites that **persist across replicates and across independent starting
   structures** (2N4P, 5MDI, AF2 models). A site that survives that is worth docking
   against; a site that appears in one frame is noise.
4. Consider **mixed-solvent / cosolvent MD**, which is the established method for exactly
   this problem — probe molecules find cryptic sub-pockets that geometric detectors miss.

### Licensing update, 2026-12-09 — MxMD may not be available

`mxmd` is **installed** on Puma but **no `MXMD` license feature exists** among the 50
licensed features (`ENVIRONMENT.md`). That is not yet decisive, because MxMD is a
Desmond-based workflow and may run on Desmond's licensed feature, as Prime MM-GBSA and IFD
do on theirs. **Settle it with one trivial job before building a plan on it.**

**Fallback, using only components confirmed licensed** (Desmond + SiteMap + Glide + Canvas):

1. Run plain explicit-solvent **Desmond** MD on the NTD and the tandem RRMs — ≥3 replicates,
   different seeds, from several starting structures (2N4P, 5MDI, 4BS2, AF2 models).
2. Run **SiteMap** across extracted frames rather than on a single conformer.
3. Report **site persistence** as a percentage of frames across replicates and starting
   structures.
4. If cosolvent probing is wanted and MxMD is unavailable, a mixed-solvent box can be built
   manually in Desmond's System Builder with a cosolvent species. This is more work and more
   protocol decisions to justify, but it uses only the licensed Desmond feature — and being
   explicit about the protocol is arguably better for publication than a black-box workflow.

This fallback is weaker than MxMD at finding small cryptic sub-pockets, and the report must
say so. It still answers the question that matters: **does a site persist, or does it move
with the conformer?**

This also gives you the receptor ensemble M4 needs for a flexible site, so it is not extra
work — it is the work.

**Report persistence as a number.** "SiteMap found a site" is not a result when SiteMap
finds different sites on different conformers of the same domain. "A site at these residues
was present in X% of frames across N replicates from M starting structures" is.

## 4. If no pocket survives

Then TDP-43's monomeric domains are not a small-molecule target by this route, and the
honest conclusions are: go fragment-based at the RRM2 site and accept low affinity as the
end point; or change modality entirely (the aggregate/fibril, degraders, ASOs); or keep
TDP-43 as the hard-target *test case* for a pipeline whose real contribution is the method.

That last framing is the one I would pick, and a negative cryptic-pocket result across a
proper ensemble is publishable in its own right.

## 5. Open

- IP: the S48/A66/N70 site is inside a **pending UA-owned claim** (US20230250094A1). As a
  UA researcher this is navigable, but know it before building a thesis on that pocket.
- Whether Y43/L56/D65 and S48/A66/N70 are adjacent faces or genuinely separate sites was
  **not checked** — superpose 2N4P and 5MDI in Maestro and look. If they overlap, the
  disagreement is less damning than it reads.
- Still blocking everything: the **Schrödinger release number**, and which **biophysical
  assays** you can actually get run.
