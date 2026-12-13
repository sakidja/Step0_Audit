# Step 0 audit of OpenAI's manuscripts of 12 December 2026

The Step 0 source scan (`source_scan_v1.py` of this repository, unchanged) run on all 27 Lean challenge statements of OpenAI's twelve manuscripts [1], repository github.com/openai/math at commit 0a7d702ba75db81ba09de7600adeefcd637588c1.

## Files

| File | What it is |
|---|---|
| run_step0_openai_dec12_all27_v1.sh | clones this repository and OpenAI's at the commit above, then scans each statement against the import closure of its solution module |
| step0_openai_dec12_all27_output_v1.txt | the full output, statement by statement |

To rerun: `bash run_step0_openai_dec12_all27_v1.sh`. The output is the same line for line.

## Result

No second moment in any of the 27 statements: the statement files carry none, or a norm only. An inner product in all 27 proofs. The scan finds it directly in the import closure of 14 statements; the other 13 reach the same files only through `public import`, which `source_scan_v1.py` does not trace.

| Problem (statements) | Statement | Inner product in the proof |
|---|---|---|
| Extended Riemann (2) | none | 2 to 3 imports below |
| abc (4) | none | 4 to 6 imports below |
| Vojta (3) | none or a norm | 6 to 8 imports below |
| Zilber Pink (1) | none (the one hit is a compiler setting) | in the solution file |
| Schanuel (2) | none | 2 imports below |
| p adic Schanuel (1) | p adic norm only | 2 imports below |
| Leopoldt, zeta values, other transcendence (14) | none or a norm | 3 to 4 imports below |

Every one of these problems asks for a bound. With no second moment in the statement, the ruler that sets the bound comes from the proof, and every result is conditional on it.

The same five problems written as a normalized quantum register and read on one ancilla: [github.com/sakidja/Phase_Coherence_Check](https://github.com/sakidja/Phase_Coherence_Check).

## Reference

[1] OpenAI, mathematics manuscripts and Lean challenges, [github.com/openai/math](https://github.com/openai/math), commit 0a7d702ba75db81ba09de7600adeefcd637588c1 (12 December 2026).

## Acknowledgement

AI (LLM) assistance (Claude, Anthropic) was used in preparing code and text. The framework, calculations and analysis are the author's, and the author takes full responsibility for the scientific content.
