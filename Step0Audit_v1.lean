/-
Forensics of a Leak, Part IV: Here's the Litmus Test
Step 0 audit for Lean 4.  One file, no dependencies beyond Lean itself.

The claim under test.  A bound needs a second moment.  A second moment is a length,
a distance or a measure.  In a formal proof such a structure can enter in two ways:

  DECLARED     it is in the statement of the theorem (the problem supplies it), or
  STEP 0 INPUT it is absent from the statement and brought in inside the proof.

`#step0 T` reads the theorem `T` as the kernel stores it and reports which of the two
happened.  It does not judge whether the steps are valid; Lean already did that.
It reports where the length came from.

Part 1 is the audit command.  Part 2 is three small theorems, checked by Lean, that
say why the answer matters.  Part 3 runs the command on three toy theorems.
-/
import Lean
open Lean Elab Command

namespace Step0

/-! ## Part 1. The audit command -/

/-- A name is on the watchlist when one of its components is one of these words.
    They are the structures that carry a length, a distance, a measure or a variance. -/
def watchWords : List (String × String) := [
  ("Inner", "inner product"), ("InnerProductSpace", "inner product"),
  ("Norm", "norm"), ("NNNorm", "norm"), ("NormedAddCommGroup", "norm"),
  ("NormedAddGroup", "norm"), ("SeminormedAddCommGroup", "norm"),
  ("SeminormedAddGroup", "norm"), ("NormedSpace", "norm"),
  ("Dist", "distance"), ("EDist", "distance"), ("MetricSpace", "distance"),
  ("PseudoMetricSpace", "distance"), ("EMetricSpace", "distance"),
  ("MeasurableSpace", "measure"), ("MeasureSpace", "measure"), ("Measure", "measure"),
  ("MeasureTheory", "measure"), ("Lp", "L^p space"), ("L2", "L^2 space"),
  ("variance", "variance"), ("Var", "variance")]

/-- The kind of structure a constant belongs to, if it is on the watchlist. -/
def watchKind (c : Name) : Option String :=
  c.components.findSome? fun comp =>
    (watchWords.find? fun (w, _) => comp.toString == w).map (·.2)

/-- Libraries are the boundary of the walk: we record what a proof takes from them
    and what that item's own statement requires, and we do not walk their internals. -/
def libraryRoots : List Name :=
  [`Init, `Std, `Lean, `Mathlib, `Batteries, `Aesop, `Qq, `ProofWidgets, `Plausible]

def isLibrary (env : Environment) (c : Name) : Bool :=
  match env.getModuleIdxFor? c with
  | none => false
  | some idx => libraryRoots.contains (env.header.moduleNames[idx.toNat]!).getRoot

/-- Every constant reachable from an expression.

    Statement mode (`proof := false`): the meaning of a statement includes its definitions,
    so we open every definition it uses, library or not, and never open a proof.

    Proof mode (`proof := true`): inside the project we open definitions and proofs alike.
    At a library item we read its statement only: what it requires is what the prover took. -/
def reach (env : Environment) (e : Expr) (proof : Bool) : NameSet := Id.run do
  let mut seen : NameSet := {}
  let mut todo : Array Expr := #[e]
  while !todo.isEmpty do
    let cur := todo.back!
    todo := todo.pop
    for c in cur.getUsedConstants do
      if seen.contains c then continue
      seen := seen.insert c
      let some info := env.find? c | continue
      todo := todo.push info.type
      let isThm := match info with | .thmInfo _ => true | _ => false
      let openBody := if proof then !isLibrary env c else !isThm
      if openBody then
        if let some v := info.value? (allowOpaque := true) then todo := todo.push v
  return seen

def watched (s : NameSet) : List (Name × String) :=
  (s.toList.filterMap fun c => (watchKind c).map (c, ·)).mergeSort fun a b => a.1.toString ≤ b.1.toString

def kinds (l : List (Name × String)) : List String :=
  (l.map (·.2)).eraseDups

/-- `#step0 T` : where does the length in the proof of `T` come from? -/
elab "#step0 " id:ident : command => do
  let env ← getEnv
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let some info := env.find? name | throwError "unknown constant {name}"
  let inStatement := watched (reach env info.type (proof := false))
  let inProof := match info.value? (allowOpaque := true) with
    | some v => watched (reach env v (proof := true))
    | none => []
  let brought := inProof.filter fun (c, _) => !(inStatement.any (·.1 == c))
  let newKinds := (kinds brought).filter fun k => !(kinds inStatement).contains k
  -- soundness line, kept apart from step 0: the axioms the kernel was asked to accept
  let axioms ← liftCoreM <| collectAxioms name
  let odd := axioms.filter fun a => !(a == ``propext || a == ``Quot.sound || a == ``Classical.choice)
  let show1 (l : List (Name × String)) : MessageData :=
    if l.isEmpty then m!"    (none)" else
      MessageData.joinSep (l.map fun (c, k) => m!"    {c}   [{k}]") "\n"
  let verdict : MessageData :=
    if inStatement.isEmpty && inProof.isEmpty then
      m!"CLEAN. No length, distance or measure in the statement or in the proof."
    else if newKinds.isEmpty then
      m!"DECLARED. Every kind of structure the proof uses is already in the statement: {kinds inStatement}."
    else
      m!"STEP 0 INPUT. The proof brings in {newKinds}, which the statement does not contain."
  logInfo m!"Step 0 audit of '{name}'\n\
    \n  In the statement (supplied by the problem):\n{show1 inStatement}\
    \n  In the proof only (supplied by the prover):\n{show1 brought}\
    \n  Axioms beyond the standard three: {if odd.isEmpty then m!"none" else m!"{odd}"}\
    \n\n  Verdict: {verdict}"

/-! ## Part 2. Why the answer matters: three theorems

These use integers only, so that nothing is hidden in a library. -/

/-- 1. The mean alone gives no bound.  Fix the sum `s` of two numbers (twice their mean).
    For every proposed bound `B` there are two numbers with that sum, one of them above `B`. -/
theorem no_bound_from_mean (s B : Int) : ∃ a b : Int, a + b = s ∧ B < a :=
  ⟨B + 1, s - B - 1, by omega, by omega⟩

/-- 2. With the second moment supplied, the bound exists (Samuelson, two points).
    If `s` is the sum and `q` the sum of squares, then `(2a - s)² ≤ 2q - s²`:
    the distance of `a` from the mean is bounded by the spread, and by nothing else. -/
theorem bound_from_second_moment (a b : Int) :
    (2 * a - (a + b)) * (2 * a - (a + b)) = 2 * (a * a + b * b) - (a + b) * (a + b) := by
  grind

/-- 3. The length is an input.  One space, two inner products, one vector, two lengths. -/
def ipA (x y : Int × Int) : Int := x.1 * y.1 + x.2 * y.2
def ipB (x y : Int × Int) : Int := x.1 * y.1 + 4 * (x.2 * y.2)

theorem length_is_an_input : ipA (0, 1) (0, 1) ≠ ipB (0, 1) (0, 1) := by decide

end Step0

/-! ## Part 3. The command on three toy theorems -/

namespace Demo

theorem sq_nonneg (a : Int) : 0 ≤ a * a := by
  cases Int.le_total 0 a with
  | inl h => exact Int.mul_nonneg h h
  | inr h => exact Int.mul_nonneg_of_nonpos_of_nonpos h h

/-- A stand in for an inner product: a pairing with nonnegative squared length. -/
class Inner (E : Type) where
  ip : E → E → Int
  ip_self_nonneg : ∀ x : E, 0 ≤ ip x x

instance : Inner (Int × Int) where
  ip x y := x.1 * y.1 + x.2 * y.2
  ip_self_nonneg x := Int.add_nonneg (sq_nonneg x.1) (sq_nonneg x.2)

/-- (i) The statement supplies the inner product.  The input is declared. -/
theorem declared {E : Type} [Inner E] (x : E) : 0 ≤ Inner.ip x x :=
  Inner.ip_self_nonneg x

/-- (ii) The statement speaks of two integers and nothing else.
    The proof chooses an inner product on pairs and reads the bound off it. -/
theorem brought_in (a b : Int) : 0 ≤ a * a + b * b :=
  Inner.ip_self_nonneg (E := Int × Int) (a, b)

/-- (iii) No length anywhere. -/
theorem clean (a b : Int) : a + b = b + a := Int.add_comm a b

end Demo

#step0 Demo.declared
#step0 Demo.brought_in
#step0 Demo.clean
#step0 Step0.no_bound_from_mean
