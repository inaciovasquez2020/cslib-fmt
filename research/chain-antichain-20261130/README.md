# Chain–antichain relational classification (candidate)

Intended destination: `inaciovasquez2020/cslib-fmt`, `FMT/Invariants/ChainAntichain.lean`.

The statement uses a binary relation and explicit transitivity/antisymmetry assumptions. For a partial order, the partition is exactly the ordinal sum of the nonmaximal chain and maximal antichain; finiteness is not necessary for the partition statement. The universal sentence has three variables and quantifier rank three, but integration into a formal first-order syntax/semantics API is not included. The inspected `FMT/Logic/FOkSyntax.lean` only exposes a structure carrying a natural number `k`.

Provenance: the forward invariant comes from the verified Chronos `generalHistoryNoIsolatedEdge` theorem. The converse and two-forbidden-pattern characterization are independent mathematical deductions. This module is new and has not been compiled. No assertion of novelty, upstream acceptance, or repository integration is made.

Target Lean: 4.30.0-rc1; Mathlib: 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7 (inspected remote CSLIB-FMT lakefile). Before promotion, compile with the actual target toolchain and audit the five printed declarations; inspect the root import and the repository diff. No Chronos dependency is required.

Bounded computational validation: `verify.py` enumerates every naturally labeled poset through six elements. All 5,232 transitive orders satisfy agreement of the three characterizations. Every finite poset can be naturally labeled by a linear extension, so this covers all isomorphism classes within the bound. This is not a Lean compiler receipt. The result is in `VERIFICATION.json`.
