# Lower-set deletion and restriction fibers

Status: general deletion equivalence previously Lean-verified in Chronos (4.29.0); exact original source and recorded axiom log preserved here. New Mathlib LowerSet-native candidate: paper proof and bounded computation PASS; Lean 4.30.0-rc1 compilation and new axiom audit NOT_RUN. No import into the verified default library.

## Theorem

For a partial order P and b in P, D = P minus b and T = {x : neither x <= b nor b <= x}. Let L = {x in D : x <= b}, U = {x in D : not b <= x}. Restriction from lower sets of P to lower sets of D is surjective: downward closure of a lower set J of D restricts back to J.

The only possible extensions of J are J and J union {b}. The first is downward closed iff J is contained in U; the second iff J contains L. At least one is valid: if J contains an element above b then downward closure in D forces all strict predecessors of b into J. Both are valid exactly when L ⊆ J ⊆ U. They are distinct. The interval [L,U] is order-isomorphic to the lower sets of T via restriction and A ↦ L union A; downward closure follows by transitivity and the definition of T. The maps are inverse and preserve inclusion. No finiteness assumption.

Consequently lower sets of P are in bijection with the disjoint sum of lower sets of D and T (canonical downward-closure extension plus the exceptional extension). This gives the finite cardinality recurrence, also classical via antichains/independent sets. The lattice-theoretic fiber structure relates to interval doubling. No mathematical priority or external library adoption is asserted.

## Files and provenance

- reference/PivotalIdealEquivalence.lean and reference/PivotalIdealEquivalence.replay.log: byte-identical from Chronos commit b9803c6f5210047824a3f9b6c2ad8159f6904a2f, original Git blobs 598dc50a6f825545bb454d92c0b130ccbab22a9c and fe4343cd74125d475c720636a2f61fa02ed42f20. Their original proof uses the custom IdealOn type.
- LowerSetFibers.lean: independent native LowerSet adaptation of the stronger structural theorem; seven audited-target declarations, including an actual OrderIso candidate. No new Lean verification claimed.
- verify.js: exact bit-mask exhaustive check through n=6, resource guards at 40,000 edge masks and 30 seconds. Every finite poset admits a linear extension, so natural labeling covers all isomorphism classes within the bound.
- VERIFICATION.json: actual replay result in the JS execution environment. The elapsed time is informational and not expected to reproduce byte-for-byte.

Target CSLIB-FMT Lean 4.30.0-rc1, Mathlib 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7. Prior Chronos Lean 4.29.0, Mathlib 69cbc416b3f58ba11e331db067644d0508e78341. Source inspection of the target LowerSet API is not compilation. No dependency on Chronos is needed for the new candidate. The existing deletion proof is archived, not imported. Formal FO syntax/semantics integration remains separate. Promote only after target compilation, axiom audit, import/build checks, and review.
