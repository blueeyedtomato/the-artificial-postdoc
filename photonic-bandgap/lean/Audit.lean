import Lean
import Bandgap

/-!
# Dependency audit

Walk the kernel dependencies of *all safe* declarations in the Bandgap
namespace, including private declarations. Compiler-only unsafe helpers
are excluded from the roots. Use one visited set for the
whole walk. Fail on every axiom except Lean's three standard principles.
This audit checks dependencies. It cannot discharge ordinary hypotheses
or confirm that a proposition matches an informal paper.
-/

open Lean in
run_cmd do
  let env ← getEnv
  let mut roots : Array Name := #[]
  for (n, ci) in env.constants do
    if !ci.isUnsafe && (`Bandgap).isPrefixOf (privateToUserName n) then
      roots := roots.push n
  if roots.isEmpty then throwError "No Bandgap declarations found"
  let walk : CollectAxioms.M Unit := roots.forM CollectAxioms.collect
  let (_, s) := (walk.run env).run {}
  for a in s.axioms do
    unless [``propext, ``Quot.sound, ``Classical.choice].contains a do
      throwError "Unexpected axiom {a}"
  logInfo m!"Checked {roots.size} safe declarations (including generated ones). Used axioms: {s.axioms}"

#print axioms Bandgap.Matching.step
#print axioms Bandgap.Matching.earlier_unchanged
#print axioms Bandgap.Matching.finite_matching
#print axioms Bandgap.Fields.matrix_step
#print axioms Bandgap.Assembly.eliminate
#print axioms Bandgap.Reduction.positive_weights
#print axioms Bandgap.SecondOrder.degree_two
#print axioms Bandgap.Moments.of_slab_identities
#print axioms Bandgap.Maxwell.no_gap_at_one
#print axioms Bandgap.Maxwell.mode_iff_electric
#print axioms Bandgap.Maxwell.candidate_of_windows_and_comparison

-- Print hypotheses as well as dependencies. In particular, a type of
-- the form P → Q can pass the dependency audit while P remains open.
#print Bandgap.Maxwell.Candidate
#print Bandgap.Maxwell.PolyhedralExistence
#print Bandgap.Maxwell.QuantitativeClaim
#check Bandgap.Maxwell.no_gap_at_one
#check Bandgap.Maxwell.infimum_of_existence
#check Bandgap.Maxwell.candidate_of_windows_and_comparison
#check Bandgap.Matching.step
#check Bandgap.Fields.matrix_step
#check Bandgap.Assembly.eliminate
#check Bandgap.Weights.degree_zero
#check Bandgap.FirstOrder.degree_one
#check Bandgap.SecondOrder.degree_two
#check Bandgap.Reduction.order_ninety
#check Bandgap.Moments.of_slab_identities
