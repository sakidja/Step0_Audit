#!/bin/bash
# Step 0 source scan on the Lean statement of the (weak) Birch and Swinnerton Dyer conjecture
# over Q in OpenAI's manuscript of 19 December 2026 ("On the Birch and Swinnerton-Dyer
# Conjecture for elliptic curves over Q").
# Repository github.com/openai/math, commit 25d68c071b4859f800ddbe07a3d51f37830104d2.
#
# Downloads only the files the scan reads (the two statement files and the import closure
# of the proof entry), using fetch_import_closure_v2.py, which must sit in the same folder
# as this script. Then runs source_scan_v1.py and source_scan_v2.py of Step0_Audit, unchanged.
# Needs bash, git and python3, not Lean. Run:  bash run_step0_openai_dec19_bsd_v1.sh
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
if [ ! -f "$HERE/fetch_import_closure_v2.py" ]; then
  echo "fetch_import_closure_v2.py must be in the same folder as this script: $HERE"; exit 1
fi
COMMIT=25d68c071b4859f800ddbe07a3d51f37830104d2
ENTRY=OAI.NumberTheory.BSD.WeakBSD
STMTS="OAI/NumberTheory/BSD/WeakBSD.lean ComparatorChallenges/BSD.lean"
mkdir -p step0_openai_dec19_bsd_run && cd step0_openai_dec19_bsd_run
[ -d Step0_Audit ] || git clone --depth 1 https://github.com/sakidja/Step0_Audit.git
[ -d math ] || git clone --filter=blob:none --no-checkout https://github.com/openai/math.git
python3 "$HERE/fetch_import_closure_v2.py" math $COMMIT lean $ENTRY $STMTS
OUT=step0_openai_dec19_bsd_output_v1.txt
scan () {
  echo "### BSD, $1, commit $(git -C math rev-parse HEAD)"
  echo "\$ python3 $1 math/lean $ENTRY $STMTS"
  python3 Step0_Audit/$1 math/lean $ENTRY $STMTS
  echo
}
{
scan source_scan_v1.py
scan source_scan_v2.py
} | tee $OUT
echo "Saved: $(pwd)/$OUT"
