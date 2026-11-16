# Data request — what to ask for, and from whom

Date: 2026-11-16. Supports option **C** of `M0_gate_report.md` §7. Nothing here has been
sent; every message below is a draft for you to review, edit and send yourself.

---

## 1. What we need, in priority order

Ranked by how much each item moves the **M2 gate**, not by how easy it is to ask for.

| # | Item | Why it matters | Gate effect |
| --- | --- | --- | --- |
| **1** | **The compounds that did NOT bind** in the STD-NMR screen (the nTRD series' non-hits), with structures | Experimentally determined inactives remove the decoy-bias failure mode that `CLAUDE.md` §3 M2 warns about. Property-matched computational decoys are a guess; these are data. | **Turns M2 from impossible to strong** |
| **2** | **nTRD09–nTRD28 structures as SMILES or SDF**, with each compound's screening outcome and any Kd/IC50 | The active set. Machine-readable, because the patent only has structure images. | **Required** — without it there is no enrichment set at all |
| **3** | The **~50,000-compound library** actually docked (or its identity and version) | Gives a ready-made retrospective benchmark and makes the original campaign reproducible | Strong |
| **4** | Assay protocols: **ALPHA** (TDP-43/UG6 RNA), **MST**, **STD-NMR / HSQC** conditions | M9 cascade, and the basis for setting real thresholds rather than the placeholders in `CLAUDE.md` | Required for M9 |
| **5** | Expression constructs / plasmids for **TDP-43 1–260 and 102–260** | Lets validation happen locally rather than by collaboration | High practical value |
| **6** | Any **unpublished** analogues, SAR, counter-screens, or aggregation/detergent controls | Counter-screens tell us which hits were artifacts — as valuable as the hits | High |
| **7** | Whether any **co-crystal or soaked structure** was ever attempted at the NTD pocket | A single co-crystal would restore the redocking half of M2 | Would change the pipeline |

**If you get only one thing, make it #1.** Actives are replaceable; honest experimental
inactives for this target essentially do not exist anywhere else.

## 2. Who to ask

| Route | Who | Why this route |
| --- | --- | --- |
| **Primary** | **Dr. May Khanna**, University of Florida (Pharmacology–Therapeutics) | PI of both campaigns, first-named inventor, and her UF lab still lists TDP-43 in-silico discovery. She has the data. |
| **Parallel, institutional** | **Tech Launch Arizona** | UA (Arizona Board of Regents) **owns** US20230250094A1. As a UA researcher you can ask internally for the invention-disclosure data package. This does not depend on anyone answering email. |
| **Technical** | **David D. Scott** | Built the original pipeline (UA PhD 2022) and is first author of the 2025 paper. Most likely to have the actual files. |
| **On campus** | **Vlad Kumirov** (UA, NMR; co-author on the 2025 paper) | The clearest remaining UA link, and the route to NMR capability for M9. |

Start the Tech Launch Arizona route and the email on the same day. They are independent,
and the institutional one does not go stale if nobody replies.

## 3. Draft email — to Dr. May Khanna (cc David Scott)

> **Subject:** TDP-43 NTD series — request for screening data (UArizona, structure-based screening project)
>
> Dear Dr. Khanna,
>
> I'm a researcher at the University of Arizona starting a structure-based virtual
> screening project against TDP-43, and I've been reading your group's work on the NTD
> pocket — the ACS Chemical Biology 2020 nTRD22 paper and US20230250094A1.
>
> Before running any screen I want to validate the docking setup retrospectively, and your
> campaign is the only dataset I've found that would make that possible. I'd be grateful
> for whatever you're able to share of the following:
>
> 1. Structures (SMILES or SDF) for the nTRD09–nTRD28 series, with each compound's STD-NMR
>    screening outcome — **including the compounds that did not bind**, which matter most to
>    me, since experimental non-binders are far better than computational decoys for
>    measuring enrichment.
> 2. Any measured affinities (MST Kd, ALPHA IC50) beyond the figures in the patent.
> 3. The identity and version of the ~50,000-compound library that was docked.
> 4. Assay protocols for the ALPHA RNA-displacement and MST experiments, if you're willing.
>
> I'm happy to work under whatever arrangement suits — an MTA or data-use agreement through
> Tech Launch Arizona, co-authorship on anything that results, or simply sharing back the
> retrospective benchmark once it's built, which may be useful to you independently.
>
> If some of this is easier to get from Dr. Scott or from the original files, I'm glad to be
> redirected.
>
> With thanks,
> [your name, department, UArizona]

**Before sending:** fill in your name and department, say who your PI is and which group
you're in, and add a line on what you intend to publish. The ask is substantial and lands
better with that context.

## 4. Draft note — Tech Launch Arizona

> **Subject:** Access to data underlying US20230250094A1 (TDP-43 inhibitors, UA-assigned)
>
> Hello,
>
> I'm a UArizona researcher working on structure-based screening against TDP-43. The
> application *Small molecule inhibitors of TDP-43 activity and uses thereof*
> (US20230250094A1 / WO2022015997A2) is assigned to the Arizona Board of Regents, with
> inventors Khanna, Gokhale, Francois-Moutal, Scott, Williams, Tello and Mollasalehi.
>
> I'd like to ask what is available internally from the underlying data — in particular the
> compound structures for the nTRD series with their screening outcomes — and what process
> applies to a UA researcher wanting to build on it. I'm also interested in the current
> status of the application and whether continued work in this area would be useful to the
> file.
>
> Could you point me to the right person?
>
> [your name, department, UArizona]

## 5. If the answer is no, or no one replies

The pipeline is not dead, but it changes shape:

- **Fall back to option A** of `M0_gate_report.md` §7 — benchmark the Glide setup on other
  targets of this structural class that do have co-crystals and actives, then run TDP-43 as
  an openly unvalidated, hypothesis-generating screen.
- **Reconstruct a partial active set from public sources**: nTRD22's structure is given in
  claim 4 as a chemical name and can be drawn; the remaining claim-4 structures can be read
  off the patent figures by hand; rTRD01 is commercially listed. That is perhaps a handful
  of weak actives in one or two chemotypes — enough to report as a weak sanity check, **not
  enough to claim enrichment**, and the report must say so.
- **Reconsider fragment-based** (option B), which suits both the shallow RRM surface and a
  small NTD pocket, if you have NMR or SPR access.

## 6. What is still blocked regardless of the answer

- The **Schrödinger release number**. No module name or command-line flag goes into this
  repo until it is known and checked against that release's documentation.
- **Which experimental assays you can actually get run**, and by whom. Option A collapses
  without one, and M9 cannot be written without it.
