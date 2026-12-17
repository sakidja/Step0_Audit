# Step 0 audit of OpenAI's Lean proof of Beal's conjecture

The Step 0 source scan (`source_scan_v1.py` and `source_scan_v2.py` of this repository, unchanged) run on the Lean statement of Beal's conjecture in OpenAI's manuscript of 14 December 2026, "Beal's conjecture and primes of order three" [1], repository github.com/openai/math at commit d8a83e95f2784780115951f4e26343f0de305676.

| | |
|---|---|
| Statement files | `lean/OAI/NumberTheory/Beal/GCD.lean`, `lean/ComparatorChallenges/Beal.lean` |
| Proof entry | `OAI.NumberTheory.Beal.GCD` |

## Files

| File | What it is |
|---|---|
| run_step0_openai_dec14_beal_v3.sh | clones this repository, downloads from OpenAI's repository at the commit above only the files the scan reads, then scans the statement against the import closure of the proof entry with `source_scan_v1.py` and with `source_scan_v2.py` |
| fetch_import_closure_v2.py | the download step: the statement files, the proof entry, and every file the entry reaches through its imports, read with the import pattern of `source_scan_v2.py` |
| step0_openai_dec14_beal_output_v3.txt | the full output of the two scans |

To rerun: `bash run_step0_openai_dec14_beal_v3.sh`. It needs bash, git and python3, not Lean, and takes about one minute. It downloads 925 of the 212,302 Lean files of OpenAI's repository (about 50 MB with the Git index), so the first line of each scan reads "Source: 925 Lean files". Every line after that is the same as in a scan of the whole repository, since the scan follows imports from the proof entry only.

## Result

The statement, 49 lines in one file and 29 in the other, carries none of the structures. The proof brings them in.

| | v1 | v2 |
|---|---|---|
| Statement | none | none |
| Files in the proof | 298, 11 deep | 924, 17 deep |
| Norm | 43 files, first 2 imports below | 133 files, first 2 imports below |
| Inner product space | 7 files, first 2 imports below | 18 files, first 2 imports below |
| Euclidean space | 6 files, first 5 below | 10 files, first 5 below |
| Inner product ⟪ ⟫ | 2 files, first 5 below | 6 files, first 5 below |
| Variance | 1 file, first 5 below | 3 files, first 5 below |
| Square integrable, L2 space | never | never |
| Mean square, second moment | never | never |
| Parseval | never | never |

The norm and the inner product space first appear two imports below the final theorem, in `OAI.NumberTheory.Beal.Cyclic.DegreeSixBound`.

With no second moment in the statement, the ruler comes from the proof, and the result is conditional on it.

## Reference

[1] OpenAI, "Beal's conjecture and primes of order three", manuscript and Lean development, [github.com/openai/math](https://github.com/openai/math), commit d8a83e95f2784780115951f4e26343f0de305676 (14 December 2026).

## Acknowledgement

AI (LLM) assistance (Claude, Anthropic) was used in preparing code and text. The framework, calculations and analysis are the author's, and the author takes full responsibility for the scientific content.
