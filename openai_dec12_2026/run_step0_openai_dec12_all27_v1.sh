#!/bin/bash
# Step 0 source scan (source_scan_v1.py, unchanged) on all 27 Lean challenge statements
# of OpenAI's 12 December 2026 manuscripts. Repository github.com/openai/math, commit 0a7d702b.
set -e
mkdir -p step0_openai_run && cd step0_openai_run
[ -d Step0_Audit ] || git clone --depth 1 https://github.com/sakidja/Step0_Audit.git
if [ ! -d math ]; then
  git clone --filter=blob:none --no-checkout https://github.com/openai/math.git
  (cd math && git checkout 0a7d702ba75db81ba09de7600adeefcd637588c1)
fi
OUT=step0_openai_dec12_all27_output_v1.txt
scan () {
  echo "### $1"
  echo "\$ python3 source_scan_v1.py math/lean $2 ComparatorChallenges/$1.lean"
  python3 -I Step0_Audit/source_scan_v1.py math/lean "$2" "ComparatorChallenges/$1.lean"
  echo
}
{
scan ExtendedRiemannHypothesis OAI.NumberTheory.ExtendedRiemannHypothesis.FormalConjectures
scan HeckeArtin OAI.NumberTheory.ExtendedRiemannHypothesis.Main
scan ClassicalABC OAI.NumberTheory.ABC.Main
scan EffectiveABC OAI.NumberTheory.ABC.Effective.Main
scan SharpHigherABC OAI.NumberTheory.Vojta.Unbounded.SharpHigherAbc
scan MinimalFourTermException OAI.NumberTheory.Vojta.Unbounded.Four.MinimalException
scan TruncatedVojta OAI.NumberTheory.Vojta.Main
scan EffectiveVojta OAI.NumberTheory.EffectiveVojta.SolverTheorems
scan UnboundedVojta OAI.NumberTheory.Vojta.Unbounded.RelativeTruncatedHeight
scan EffectiveZilberPink OAI.AlgebraicGeometry.ZilberPink.EffectiveTheorems
scan Schanuel OAI.NumberTheory.Transcendence.Schanuel
scan PadicSchanuel OAI.NumberTheory.Transcendence.PadicSchanuel.Theorem
scan AlgebraicIndependenceEPi OAI.NumberTheory.Transcendence.Exponential.EulerPi
scan AlgebraicIndependenceExpPi OAI.NumberTheory.Transcendence.Exponential.EulerPi
scan ComplexFourExponentials OAI.NumberTheory.Transcendence.Exponential.FourExponentials
scan ComplexLogarithms OAI.NumberTheory.Transcendence.MixedTate.NumericalPeriods
scan CurvePeriodApproximation OAI.NumberTheory.Transcendence.CurvePeriods.ApproximationAndSubspace
scan CurvePeriodSubspace OAI.NumberTheory.Transcendence.CurvePeriods.ApproximationAndSubspace
scan ExponentialPowers OAI.NumberTheory.Transcendence.Exponential.Powers
scan FourExponentials OAI.NumberTheory.Transcendence.Exponential.FourExponentials
scan HoffmanBasis OAI.NumberTheory.Transcendence.MixedTate.HoffmanBasis
scan PadicLogarithms OAI.NumberTheory.Transcendence.PadicLogarithms.AlgebraicIndependence
scan PiPolynomialApproximation OAI.NumberTheory.Transcendence.CurvePeriods.PiApproximation
scan RiemannZetaValues OAI.NumberTheory.Transcendence.MixedTate.RiemannZetaValues
scan SchanuelDiscrepancies OAI.NumberTheory.Transcendence.Schanuel.Discrepancy
scan TranscendentalExpExp OAI.NumberTheory.Transcendence.Exponential.Powers
scan ZagierMZV OAI.NumberTheory.Transcendence.MixedTate.ZagierMZV
} | tee $OUT
echo "Saved: $(pwd)/$OUT"
