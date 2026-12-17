#!/bin/bash
# Step 0 source scan on the Lean statement of Beal's conjecture in OpenAI's manuscript of
# 14 December 2026 ("Beal's conjecture and primes of order three").
# Repository github.com/openai/math, commit d8a83e95f2784780115951f4e26343f0de305676.
#
# Downloads only the files the scan reads (the two statement files and the import
# closure of the proof entry, 925 of the 212,302 Lean files of the repository), using
# fetch_import_closure_v2.py, which must sit in the same folder as this script.
# Then runs source_scan_v1.py and source_scan_v2.py of Step0_Audit, unchanged.
# v3: works with Python 3.6 and later and with older Git.
# Needs bash, git and python3, not Lean. Run:  bash run_step0_openai_dec14_beal_v3.sh
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
if [ ! -f "$HERE/fetch_import_closure_v2.py" ]; then
  echo "fetch_import_closure_v2.py must be in the same folder as this script: $HERE"; exit 1
fi
COMMIT=d8a83e95f2784780115951f4e26343f0de305676
ENTRY=OAI.NumberTheory.Beal.GCD
STMTS="OAI/NumberTheory/Beal/GCD.lean ComparatorChallenges/Beal.lean"
mkdir -p step0_openai_dec14_beal_run && cd step0_openai_dec14_beal_run
[ -d Step0_Audit ] || git clone --depth 1 https://github.com/sakidja/Step0_Audit.git
[ -d math ] || git clone --filter=blob:none --no-checkout https://github.com/openai/math.git
python3 "$HERE/fetch_import_closure_v2.py" math $COMMIT lean $ENTRY $STMTS
OUT=step0_openai_dec14_beal_output_v3.txt
scan () {
  echo "### Beal, $1, commit $(git -C math rev-parse HEAD)"
  echo "\$ python3 $1 math/lean $ENTRY $STMTS"
  python3 Step0_Audit/$1 math/lean $ENTRY $STMTS
  echo
}
{
scan source_scan_v1.py
scan source_scan_v2.py
} | tee $OUT
echo "Saved: $(pwd)/$OUT"
