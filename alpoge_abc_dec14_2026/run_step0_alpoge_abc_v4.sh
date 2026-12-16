#!/bin/bash
# Step 0 source scan on the Lean statement of the rational abc inequality in Alpoge's release,
# run on two readable third party editions of the released code (its file and theorem names
# are scrambled), one after the other, into one output file.
#
# Edition 1: github.com/1337isnot1337/alpoge-lean-deobfuscated
#            commit f87079f8ae7755d65bddfcc5b716873c413a1fc2 (2026-12-15)
#            statement Edition/Statements/AbcInequalityRationals.lean, proof entry RationalAbc
# Edition 2: github.com/lawaligned/abc-conjecture
#            commit c0afcd1dfe7a2503b0eb37b5a44731dcb0312ed7 (2026-12-15)
#            source folder src, statement Statements/AbcInequalityRationals.lean,
#            proof entry Statements.AbcInequalityRationalsProved (imports the statement and
#            Arithmetic.Assembly.Main; its README says the full project builds)
# Runs source_scan_v1.py and source_scan_v2.py of Step0_Audit, unchanged, then saves every line
# that calls Mathlib's Gaussian (v4).
# Plain bash, run in a login shell (not a batch job):  bash run_step0_alpoge_abc_v4.sh
set -e
mkdir -p step0_alpoge_abc_run && cd step0_alpoge_abc_run
[ -d Step0_Audit ] || git clone --depth 1 https://github.com/sakidja/Step0_Audit.git
if [ ! -d edition1 ]; then
  git clone --filter=blob:none --no-checkout https://github.com/1337isnot1337/alpoge-lean-deobfuscated.git edition1
  (cd edition1 && git checkout f87079f8ae7755d65bddfcc5b716873c413a1fc2)
fi
if [ ! -d edition2 ]; then
  git clone --filter=blob:none --no-checkout https://github.com/lawaligned/abc-conjecture.git edition2
  (cd edition2 && git checkout c0afcd1dfe7a2503b0eb37b5a44731dcb0312ed7)
fi
scan () {   # $1 label, $2 script, $3 source folder, $4 entry module, $5 statement file
  echo "### abc, $1, $2, commit $(git -C $3 rev-parse HEAD 2>/dev/null || git -C $(dirname $3) rev-parse HEAD)"
  echo "\$ python3 $2 $3 $4 $5"
  python3 -I Step0_Audit/$2 $3 $4 $5
  echo
}
OUT=step0_alpoge_abc_output_v4.txt
{
scan "edition 1 (1337isnot1337)" source_scan_v1.py edition1 RationalAbc Edition/Statements/AbcInequalityRationals.lean
scan "edition 1 (1337isnot1337)" source_scan_v2.py edition1 RationalAbc Edition/Statements/AbcInequalityRationals.lean
scan "edition 2 (lawaligned)" source_scan_v1.py edition2/src Statements.AbcInequalityRationalsProved Statements/AbcInequalityRationals.lean
scan "edition 2 (lawaligned)" source_scan_v2.py edition2/src Statements.AbcInequalityRationalsProved Statements/AbcInequalityRationals.lean
} | tee $OUT
echo "Saved: $(pwd)/$OUT"

# On a renamed edition, term hits can come from the editors' names or comments. Mathlib identifiers
# are never scrambled, so they are the same in the original release and in both editions.
# Every line that names Mathlib's Gaussian law, gaussianReal, is saved with file and line number.
grep -rn "gaussianReal" edition1 > gaussian_edition1.txt || true
grep -rn "gaussianReal" edition2/src > gaussian_edition2.txt || true
# The definition that sets the Gaussian variance equal to the author's norm squared, in each edition.
grep -rn --include="*.lean" "gaussianReal 0 (coneNorm" edition1 > norm_variance_edition1.txt || true
grep -rn --include="*.lean" "gaussianReal 0 (nrm" edition2/src > norm_variance_edition2.txt || true
wc -l gaussian_edition1.txt gaussian_edition2.txt norm_variance_edition1.txt norm_variance_edition2.txt
cat norm_variance_edition1.txt norm_variance_edition2.txt
