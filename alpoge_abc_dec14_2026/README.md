# Step 0 audit of Alpöge's Lean proof of the abc inequality

The Step 0 source scan run on the Lean statement of the abc inequality over the rationals in Levent Alpöge's release [1]. The released code has its file and theorem names replaced by random strings, so the scan is run on two readable editions made by third parties from that release, each pinned to a commit:

| | Edition 1 [2] | Edition 2 [3] |
|---|---|---|
| Repository | github.com/1337isnot1337/alpoge-lean-deobfuscated | github.com/lawaligned/abc-conjecture |
| Commit | f87079f8ae7755d65bddfcc5b716873c413a1fc2 | c0afcd1dfe7a2503b0eb37b5a44731dcb0312ed7 |
| Statement | `Edition/Statements/AbcInequalityRationals.lean` | `src/Statements/AbcInequalityRationals.lean` |
| Proof entry | `RationalAbc` | `Statements.AbcInequalityRationalsProved` |
| Build | abc proof tree compiles in full (2,511 modules), per its README | full project, per its README 

The readable names in each edition are the editors' choices, and the two editions name the same objects differently. Mathlib identifiers are never scrambled: they are the same in the original release and in both editions. Sections 1 and 2 rest on the scan counts and on Mathlib identifiers, never on an editor's name alone.

## Files

| File | What it is |
|---|---|
| run_step0_alpoge_abc_v4.sh | clones this repository and both editions at the commits above, scans the statement against the import closure of the proof entry with `source_scan_v1.py` and with `source_scan_v2.py`, then saves every line that names Mathlib's Gaussian |
| step0_alpoge_abc_output_v4.txt | the full output of the four scans |
| gaussian_edition1.txt, gaussian_edition2.txt | every line naming Mathlib's Gaussian law `gaussianReal`, with file and line number: 681 lines in edition 1, 482 in edition 2 |
| norm_variance_edition1.txt, norm_variance_edition2.txt | every line that sets a Gaussian variance equal to the author's norm squared: 3 lines in each edition |

To rerun: `bash run_step0_alpoge_abc_v4.sh`. It needs bash, git and python3, not Lean.

## 1. The statement: no second moment

In both editions the statement, 49 lines, carries none of the structures. The proof brings them in.

| | Edition 1, v1 | Edition 1, v2 | Edition 2, v1 | Edition 2, v2 |
|---|---|---|---|---|
| Statement | none | none | none | none |
| Files in the proof | 829, 9 deep | 829, 9 deep | 785, 13 deep | 2511, 21 deep |
| Variance | 41 files, in the entry itself | 41 files, in the entry itself | 5 files, first 4 imports below | 10 files, first 4 imports below |
| Norm | 13 files, first 1 below | 13 files, first 1 below | 14 files, first 3 below | 77 files, first 3 below |
| Square integrable, L2 space | 13 files, first 1 below | 13 files, first 1 below | 5 files, first 7 below | 37 files, first 5 below |
| Inner product space | 2 files, first 1 below | 2 files, first 1 below | never | 16 files, first 6 below |
| Mean square, second moment | 2 files, first 1 below | 2 files, first 1 below | never | never |
| Parseval | never | never | never | never |

The abc inequality asks for a bound. With no second moment in the statement, the ruler that sets the bound comes from the proof, and the result is conditional on it.

## 2. The ruler is a Gaussian variance, named in Mathlib

Both editions contain the same definition, under different editors' names. It sets the law of a variable equal to Mathlib's centered Gaussian, with variance equal to the author's norm squared:

| | Edition 1 | Edition 2 |
|---|---|---|
| Definition | `GaussianData.lean:97`, `CenteredGaussian y : y.distribution = gaussianReal 0 (coneNorm y ^ 2)` | `ActSysActionStruct.lean:50`, `Pred14 y : y.lawOn = gaussianReal 0 (nrm y ^ 2)` |
| Joint law | `GaussianCouplings.lean:183`, `C.ν = Measure.pi fun j => gaussianReal 0 (coneNorm (x j) ^ 2)` | `IsProbabilityMeasureAndMapEqAnd.lean:144`, `C.ν = Measure.pi fun j => gaussianReal 0 (nrm (x j) ^ 2)` |
| Used in | `PrimeCuts.lean:35` | `ExplicitBounds/ZeroZero/PredStepAbsFalseOne.lean:132`, the explicit bounds |

Two independent readings of the release arrive at the same Mathlib call, `gaussianReal 0 (norm ^ 2)`, so the definition is in the release, not added by an editor. The author's norm is defined so that its square is the variance.

In edition 2, which builds in full, the chain from the abc theorem down to the Gaussian reads:

1. `Arithmetic/Assembly/Main.lean:25`: the abc inequality is `abc_of_reduction` applied to `transfer_holds`.
2. `Arithmetic/Assembly/Transfer.lean:54`: `TransferProp` holds for every σ with `Struct18 ζ (σ ^ 2)`, (k + 1)F² ≤ σ and σ³ ≤ p. The second moment σ² is a hypothesis of the step the theorem uses.
3. `Arithmetic/CoreLib/JetTheory/ActSysActionStruct.lean:106 to 112`: `Struct18 ζ κ` requires κ > 0 and, in its field `normal`, the Gaussian law `Pred14` of line 50 for every uniform input.
4. `Arithmetic/Assembly/RealEqProdGaussianReal.lean:27 to 77`: the bound is computed from Mathlib's Gaussian of variance v and its density `gaussianPDFReal 0 v`.
5. `Arithmetic/CoreLib/JetTheory/RealAbsExistsLe.lean:137 to 151`: Chebyshev's bound by the variance, Mathlib's `meas_ge_le_variance_div_sq` with `variance_id_gaussianReal`.

The statement never contains a Gaussian or a variance. The bound is reached through both.

## References

[1] L. Alpöge, Lean proof of the abc conjecture (release with scrambled names), math.mit.edu/~drew/alpoge-anon-claude/source/index.html (December 2026).

[2] 1337isnot1337, alpoge-lean-deobfuscated, a readable edition of [1], [github.com/1337isnot1337/alpoge-lean-deobfuscated](https://github.com/1337isnot1337/alpoge-lean-deobfuscated), commit f87079f8ae7755d65bddfcc5b716873c413a1fc2 (15 December 2026).

[3] lawaligned, abc-conjecture, a readable edition of [1], [github.com/lawaligned/abc-conjecture](https://github.com/lawaligned/abc-conjecture), commit c0afcd1dfe7a2503b0eb37b5a44731dcb0312ed7 (15 December 2026).

## Acknowledgement

AI (LLM) assistance (Claude, Anthropic) was used in preparing code and text. The framework, calculations and analysis are the author's, and the author takes full responsibility for the scientific content.
