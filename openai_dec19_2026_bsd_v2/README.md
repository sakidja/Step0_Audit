# Step 0 audit of OpenAI's Lean proof of the Birch and Swinnerton Dyer rank conjecture

The Step 0 source scan (`source_scan_v1.py` and `source_scan_v2.py` of this repository, unchanged) run on the Lean statement of the weak Birch and Swinnerton Dyer conjecture over ℚ in OpenAI's manuscript of 19 December 2026 [1], repository github.com/openai/math at commit 25d68c071b4859f800ddbe07a3d51f37830104d2.

| | |
|---|---|
| Statement files | `lean/OAI/NumberTheory/BSD/WeakBSD.lean`, `lean/ComparatorChallenges/BSD.lean` |
| Proof entry | `OAI.NumberTheory.BSD.WeakBSD` |

## Files

| File | What it is |
|---|---|
| run_step0_openai_dec19_bsd_v1.sh | clones this repository, downloads from OpenAI's repository at the commit above only the files the scan reads, then scans the statement against the import closure of the proof entry with `source_scan_v1.py` and with `source_scan_v2.py` |
| fetch_import_closure_v2.py | the download step, the same file as in `openai_dec14_2026_beal` |
| step0_openai_dec19_bsd_output_v1.txt | the full output of the two scans, from the author's run |

To rerun: `bash run_step0_openai_dec19_bsd_v1.sh`. It needs bash, git and python3, not Lean. It downloads 14,695 Lean files of OpenAI's repository and takes about 20 minutes.

## Result

The statement, 108 lines in one file and 61 in the other, carries none of the structures. It equates two integers: the order of vanishing of the L series at s = 1 and the rank of E(ℚ). The proof brings the structures in.

| | v1 | v2 |
|---|---|---|
| Statement | none | none |
| Files in the proof | 3,084, 11 deep | 14,694, 37 deep |
| Norm | 247 files, first 2 imports below | 1,192 files, first 2 imports below |
| Inner product space | 185 files, first 3 imports below | 608 files, first 3 imports below |
| Inner product ⟪ ⟫ | 76 files, first 4 below | 266 files, first 4 below |
| Variance | 32 files, first 4 below | 143 files, first 4 below |
| Euclidean space | 8 files, first 5 below | 47 files, first 4 below |
| Square integrable, L2 space | 9 files, first 5 below | 37 files, first 5 below |
| Parseval | 1 file, first 5 below | 4 files, first 5 below |
| Mean square, second moment | never | never |

The variance first appears four imports below the final theorem, in `OAI.NumberTheory.BSD.RADCOM.C02.Book.Encode`. There the proof fixes a mean of zero (`mean_read'`) and takes the size from the variance v = log |β| of the Gaussian `gaussianReal 0 v` (`size_read'`). The variable v is not one of the statement's numbers.

The manuscript [1] states the same input in words. Page 15 requires "that each coordinate have law 𝒩(0, 2)", the normal law of mean zero and variance two; page 8 uses "mean zero and variance two" to read cos θ_p as an expectation; page 355 states that the velocities have "conditional law 𝒩(0, 2/s_j)" and normalizes them "to have variance two". None of these appears in the theorem as a hypothesis.

The number two is a choice of units: rescaling every velocity leaves the recurrence and the ratio E[U_i U_{i+1}] / E[U_i²] = cos θ_p unchanged. What the proof cannot do without is the second moment itself, a finite variance made the same at every step by the rescaling on page 355. The proof also reads the rank through a window of length L in the explicit formula (page 5), correct only up to an error of order 1/L.

With no second moment in the statement, the proof supplies it in two roles, a variance that fixes the scale and a window width that fixes the resolution, and the result is conditional on both.

## Reference

[1] OpenAI, "On the Birch and Swinnerton Dyer Conjecture for elliptic curves over ℚ", manuscript and Lean development, [github.com/openai/math](https://github.com/openai/math), commit 25d68c071b4859f800ddbe07a3d51f37830104d2 (19 December 2026).

## Acknowledgement

AI (LLM) assistance (Claude, Anthropic) was used in preparing code and text. The framework, calculations and analysis are the author's, and the author takes full responsibility for the scientific content.
