# Forensics of a Leak, Part IV: Here's the Litmus Test

**Statement of record.** A bound needs a second moment. A second moment is a length, a distance or a measure. If the problem as posed does not supply one, the proof has to bring it in, and it does so at step 0, as a definition, where no audit looks. This repository is the audit for that step. It is one Lean file. Anyone can run it.

There are two usual replies. The first is that the axioms are standard. As stated in Part III: yes, these axioms are valid, but only with the assumption that the original problem is lossless. The second is that the proofs are machine checked. They are. This test does not dispute a single checked step. It asks the machine a different question: **where did the length come from?**

## What is here

Two tools.

- `source_scan_v1.py` reads the source of a proof as text. No build is needed. Its first results are below.
- `source_scan_v2.py` is the same scan, updated to read Lean's newer import forms. See the note at the end.
- `Step0Audit_v1.lean` asks the Lean kernel. One file, no dependencies beyond Lean 4 itself. It has three parts.

**Part 1. The command `#step0 T`.** It reads the theorem `T` as the Lean kernel stores it and sorts every length, distance, measure or variance structure it finds into two lists:

- **In the statement.** The problem supplies it.
- **In the proof only.** The prover supplies it.

Then it gives one of three verdicts.

| Verdict | Meaning |
|---|---|
| CLEAN | No such structure in the statement or in the proof. |
| DECLARED | Every kind of structure the proof uses is already in the statement. |
| STEP 0 INPUT | The proof brings in a kind of structure that the statement does not contain. |

It also lists any axiom beyond Lean's standard three, on a separate line. Axioms are not where step 0 happens: an inner product enters as a definition, and a definition adds no axiom.

**Part 2. Three theorems, proved in the file.** They say why the verdict matters. They use integers only, so nothing is hidden in a library.

1. `no_bound_from_mean`. Fix the sum of two numbers. For every proposed bound there are two numbers with that sum, one of them above the bound. The mean alone bounds nothing.
2. `bound_from_second_moment`. With the sum of squares supplied, the distance from the mean is fixed by the spread (Samuelson's inequality at two points).
3. `length_is_an_input`. One space, two inner products, one vector, two different lengths.

**Part 3. The command run on three toy theorems**, one for each verdict.

## How to run it

In the browser: open https://live.lean-lang.org, paste the whole file, and read the messages on the right.

On your own machine, with Lean 4 installed:

```
lean Step0Audit_v1.lean
```

What it prints, verbatim:

```
Step 0 audit of 'Demo.declared'

  In the statement (supplied by the problem):
    Demo.Inner   [inner product]
    Demo.Inner.ip   [inner product]
  In the proof only (supplied by the prover):
    Demo.Inner.ip_self_nonneg   [inner product]
  Axioms beyond the standard three: none

  Verdict: DECLARED. Every kind of structure the proof uses is already in the statement: [inner product].
Step 0 audit of 'Demo.brought_in'

  In the statement (supplied by the problem):
    (none)
  In the proof only (supplied by the prover):
    Demo.Inner   [inner product]
    Demo.Inner.ip   [inner product]
    Demo.Inner.ip_self_nonneg   [inner product]
    Demo.Inner.mk   [inner product]
  Axioms beyond the standard three: none

  Verdict: STEP 0 INPUT. The proof brings in [inner product], which the statement does not contain.
Step 0 audit of 'Demo.clean'

  In the statement (supplied by the problem):
    (none)
  In the proof only (supplied by the prover):
    (none)
  Axioms beyond the standard three: none

  Verdict: CLEAN. No length, distance or measure in the statement or in the proof.
Step 0 audit of 'Step0.no_bound_from_mean'

  In the statement (supplied by the problem):
    (none)
  In the proof only (supplied by the prover):
    (none)
  Axioms beyond the standard three: none

  Verdict: CLEAN. No length, distance or measure in the statement or in the proof.
```

Tested with Lean 4.32.0. The file compiles with no errors and no warnings.

## How to audit a real proof

1. Build the formal proof you want to audit, as its authors instruct.
2. Copy `Step0Audit_v1.lean` into that project.
3. In a new file, import the module that holds the final theorem and the audit file, then write `#step0` followed by the name of the final theorem.
4. Read the two lists and the verdict.

The walk treats Lean's own libraries and Mathlib as the boundary. For the statement it opens every definition, since the meaning of a statement includes its definitions. For the proof it opens everything inside the project, and at a library item it records what that item requires.

## What the test shows, and what it does not

- It shows **use and declaration**: which structures the proof uses, and whether the statement contains them. That is a fact about the proof term, read from the kernel.
- It does not by itself show that the structure is **essential**. That is what Part 2 is for: without a second moment there is no bound, and the length is not determined by the space.
- The watchlist is a short list of names at the top of the file. It is meant to be read, questioned and extended.

## First results: source scan of three formal proofs

Before any build, the source of a formal proof can be read as text. `source_scan_v1.py` does that. It asks whether the statement contains a length, a distance, a measure or a variance, how many files of the proof contain one, and how many imports below the final theorem each first appears.

All three proofs give the same picture: **the statement contains none, and the proof brings them in.**

| | Riemann hypothesis (Alpöge) | VP ≠ VNP (Anthropic) | VP ≠ VNP (OpenAI) |
|---|---|---|---|
| Statement | `Main.lean` and `Statements.lean`, 28 lines | `Statement.lean`, 98 lines | `ComparatorChallenges/VPVNP.lean`, 59 lines |
| Structures in the statement | none | none | none |
| Files in the proof | 175,187 | 321 | 3,189 |
| Inner product space | 11,322 files, first 5 imports down | 1 file, 6 imports down | 3 files, 11 imports down |
| Euclidean space | 1,646 files, 5 imports down | 9 files, 3 imports down | 2 files, 11 imports down |
| Norm | 22,087 files, 4 imports down | 7 files, 3 imports down | 4 files, 11 imports down |
| Parseval or Plancherel | 992 files, 3 imports down | none | 3 files, 18 imports down |
| Mean square or second moment | 920 files, 6 imports down | none | 3 files, 17 imports down |
| Variance | 261 files, 6 imports down | 1 file, 7 imports down | 5 files, 12 imports down |

What the files themselves say:

- **Riemann.** Parseval first appears three imports below `Main`, in a directory named `ThetaParseval` that holds 780 files. The file that assembles the final theorem takes as inputs statements named `RallisInnerProductConvergent` and `L2ExtensionLogCanonical`.
- **VP ≠ VNP (Anthropic).** The statement speaks of arithmetic circuits over any field. Three imports below the solution, `Paper/Rate.lean` places points in `EuclideanSpace ℝ (Fin k)` and fixes their norm at `2 / (9 * √k)`. A file is named `Nc/Price/Norm.lean`, and `Nc/Cat/Core.lean` cites "the inequality of variances".
- **VP ≠ VNP (OpenAI).** The statement speaks of gate tables over any field. Eleven imports below it, `SpectralGeometry.lean` imports `Mathlib.Analysis.InnerProductSpace.PiL2` and measures distances to a centroid in `EuclideanSpace ℝ ι`. `Barycenter.lean` proves `exists_barycenter_variance`, "the squared-distance variance bound".

Sources scanned, at these commits:

| Proof | Repository | Commit |
|---|---|---|
| Riemann | github.com/tamnd/riemann-lean (the release of 2026-11-20, unchanged) | `54f24d40` |
| VP ≠ VNP (Anthropic) | github.com/anthropics/formal-math, folder `vp-vnp` | `6bb031d7` |
| VP ≠ VNP (OpenAI) | github.com/openai/math, folder `lean` | `231fff3d` |

## The output, verbatim

One script, run once on each proof. Clone the three public repositories, run the three commands, and compare with what is printed here.

### Riemann hypothesis (Alpöge)

```
$ python3 source_scan_v1.py riemann-lean/lean/src Main Main.lean Statements.lean
Source: 175187 Lean files, 17374215 lines

1. The statement
   Main.lean: 12 lines; structures found: none
   Statements.lean: 16 lines; structures found: none

2. The proof: 175187 files in the import closure of Main, deepest at 43 imports
   structure                          files   first appears
   inner product space                11322   5 imports below Main, in Development.AbelianVarietyTheory.Proofs.DivisorProofs.InfinitesimalEquivalenceUnitaryGroupPQ
   inner product ⟪ ⟫                   2137   5 imports below Main, in Development.AbelianVarietyTheory.Proofs.DivisorProofs.InfinitesimalEquivalenceUnitaryGroupPQ
   Euclidean space                     1646   5 imports below Main, in Development.AbelianVarietyTheory.Proofs.DivisorProofs.MetaplecticRepresentationHolds
   norm ‖ ‖                           22087   4 imports below Main, in Development.AutomorphicArithmetic.CharacterBoxes.ClaimStrip
   Parseval / Plancherel                992   3 imports below Main, in Development.AutomorphicArithmetic.Foundations.GaloisRepresentations.IntegralStructures.RowSrc
   mean square / second moment          920   6 imports below Main, in Development.AbelianVarietyTheory.Definitions.GlobalTwisting.DiscreteSeriesCoefficientsCuspidalBis
   square integrable / L2 space        1965   3 imports below Main, in Development.AutomorphicArithmetic.AutomorphicVarieties.ModularityArgument.ThresholdArguments.DenseThresholdCases.TopMainZj
   variance                             261   6 imports below Main, in CompanionTheory.RealGroups.DiscreteSeries.DiscreteSeriesClassification.EquivariantSections.KeyIdentityHolds
```

### VP ≠ VNP (Anthropic)

```
$ python3 source_scan_v1.py formal-math/vp-vnp Solution Statement.lean
Source: 324 Lean files, 72932 lines

1. The statement
   Statement.lean: 98 lines; structures found: none

2. The proof: 321 files in the import closure of Solution, deepest at 18 imports
   structure                          files   first appears
   inner product space                    1   6 imports below Solution, in Nc.CaseI.Geo
   inner product ⟪ ⟫                      0   never
   Euclidean space                        9   3 imports below Solution, in Paper.Rate
   norm ‖ ‖                               7   3 imports below Solution, in Paper.Rate
   Parseval / Plancherel                  0   never
   mean square / second moment            0   never
   square integrable / L2 space           0   never
   variance                               1   7 imports below Solution, in Nc.Cat.Core
```

### VP ≠ VNP (OpenAI)

```
$ python3 source_scan_v1.py math/lean OAI.Computability.VPVNP.ClassSeparation ComparatorChallenges/VPVNP.lean
Source: 191856 Lean files, 33405684 lines

1. The statement
   ComparatorChallenges/VPVNP.lean: 59 lines; structures found: none

2. The proof: 3189 files in the import closure of OAI.Computability.VPVNP.ClassSeparation, deepest at 22 imports
   structure                          files   first appears
   inner product space                    3   11 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.VPVNP.SpectralGeometry
   inner product ⟪ ⟫                      1   13 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.VPVNP.SpectralSectorQuadratic
   Euclidean space                        2   11 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.VPVNP.SpectralGeometry
   norm ‖ ‖                               4   11 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.VPVNP.SpectralGeometry
   Parseval / Plancherel                  3   18 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.BinPacking.Expanders.SpectralCut
   mean square / second moment            3   17 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.BinPacking.PCP.PoweringMomentBound
   square integrable / L2 space           0   never
   variance                               5   12 imports below OAI.Computability.VPVNP.ClassSeparation, in OAI.Computability.VPVNP.Barycenter
```

**What a source scan is.** It is a count of what the text contains and where. It needs no build and anyone can repeat it in minutes. It does not by itself prove that the final theorem depends on each of those files. That is what `#step0` settles, from the kernel, once an archive is built.

## Status of the kernel audits

The `#step0` command has been run on the toy theorems in the file. It has not yet been run on the three archives, because each must be built first. Anyone who has one built can run it with one line. Results will be added here with the theorem name, the toolchain and the full output.

## The series

- Part I: Where σ Enters VP ≠ VNP
- Part II: Where λ Enters Riemann
- Part III: Step 0 Is Not Audited
- Part IV: Here's the Litmus Test (this repository)

## References

1. P. A. Samuelson, J. Am. Stat. Assoc. 63 (324), 1522 (1968).
2. J. Hadamard, Princeton Univ. Bull. 13, 49 (1902).

## Acknowledgement

AI (LLM) assistance (Claude, Anthropic) was used in preparing code and text. The framework and the analysis are the author's, who takes full responsibility for the scientific content.

Ridwan Sakidja, Missouri State University

## Note: the audit rests on the inner product (8 December 2026)

**The audit rests on the inner product.** In all three proofs the statement contains no inner product, and the proof brings one in: 5 imports below the final theorem for the Riemann hypothesis, 6 for VP ≠ VNP (Anthropic) and 11 for VP ≠ VNP (OpenAI). An inner product space is a named structure in Lean, so each hit is the structure itself. That is the finding of this repository, and it stands on those rows alone.

The variance row is a listing only. Its pattern in `source_scan_v1.py` excludes "invariance" and "covariance" but not "equivariance", so any listing of variance should be read with "equivariance" stripped out. With it stripped, at the same commits, the Riemann count is 13 files, first 9 imports down (printed: 261 files, 6 imports down). For the two VP ≠ VNP proofs every counted file is a real variance: 1 file and 5 files, as printed. To strip it yourself, use this pattern in place of the variance line of the script:

```
(?<![iI]n)(?<![cC]o)(?<![qQ]ui)[vV]ariance
```

## Note: source_scan_v2.py (15 December 2026)

`source_scan_v1.py` reads only lines that begin with `import`. Newer Lean code also writes `public import`, `private import`, `meta import` and `import all`. Version 1 skips those lines, so on code written that way it follows only part of the import chain. `source_scan_v2.py` reads all of these forms and so follows the full chain. That one line is the only change; the patterns and the output format are the same as in version 1.

Version 2 gives the same output as version 1 on the three proofs above.

The Lean audit `#step0` in `Step0Audit_v1.lean` is not affected. It walks the constants of the theorem as the kernel stores them, not the import lines.
