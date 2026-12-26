# Cross-repository theorem-fit and U16 placement audit — 2026-12-25

**Status:** DOCUMENTATION_ONLY / CROSS_REPO_POINTERS / NO_NEW_LEAN_PROOF  
**Destination:** `inaciovasquez2020/cslib-fmt`  
**Audited base:** `3fbdd2b191eeda9d2a725392d3692d6ad4a7c2b2`  
**Inventory:** 76 accessible repositories under `inaciovasquez2020` were listed at the audit date. Mathematical sources, status locks, and representative README files were examined for the focused candidates below. This is **not** an exhaustive independent theorem or axiom audit of all 76 repositories.

## Placement rule

This library's declared role is finite-model theory: FO^k locality, EF games, finite graph distance, local types, factorization, and graph-invariant interfaces. A theorem is **not** proved in `cslib-fmt` merely because this file links to an externally verified theorem. Transitive importability requires a separate declaration/hypothesis comparison, version/pin audit, and native Lean build. The current library pins Lean `v4.30.0-rc1`, mathlib `0c154d67103f74be3a0f2c509f72ccbf5be9f2a7`, and `urf_core` `422294157daa95a8e7d95a0ce79caf5492821a9c`.

## Ranked candidates and evidence

### A. FO^3 graph-distance distinguishing example — LEAN_VERIFIED / MERGED

**Upstream:** [`fo4-constraint-isolation`, proof revision `72015d9`](https://github.com/inaciovasquez2020/fo4-constraint-isolation/blob/72015d9afef0298fbd9e2985e1d98ca49b19b5fa/proofs/fo3-distance/FO3Distance.lean) · [merged PR #3](https://github.com/inaciovasquez2020/fo4-constraint-isolation/pull/3).

**Named proof:** `FO4.ConstraintIsolation.concrete_fo3_distinguishing_sentence`, supported by `distanceFormula_rank`, `distanceFormula_semantics`, `connectedSentence_rank`, `connectedSentence_semantics`, and the concrete graph lemmas.

**Scope:** The eight-cycle and disjoint union of two four-cycles both have rooted radius-one neighborhoods that are three-vertex paths, yet a particular three-variable sentence of quantifier rank four holds in the former and fails in the latter. Upstream records nine audited declarations and passing CI. This is a concrete radius/logic counterexample, **not** a proof of general Gaifman locality or a global rigidity theorem.

**Integration:** A finite-graph/FO^k example after explicitly identifying `FO4.ConstraintIsolation.Formula`, `Holds`, `Reach`, and their graph model with existing FMT interfaces. This integration was completed in [PR #200](https://github.com/inaciovasquez2020/cslib-fmt/pull/200), production commit `6f30f69ced6bb22a17aa1726b8823f3000890f4b`. The local theorem `CSLIB.FMT.UnguardedFO.FO3Bridge.radius_one_rank_four_counterexample` passed all six CI checks, the 8,333-job build and 19 permitted-axiom audits at proof revision `458c96e54c50ba0360e1614debf12248c2883aec`.

### B. Radius-local cycle span versus bounded support — relevant; NOT_IMPORTED

**Upstream:** [`urf-core`, `GeneralRadiusEquivalence.lean` at `2df13a2`](https://github.com/inaciovasquez2020/urf-core/blob/2df13a2432c034be02770c88b7a856a9b66b0809/lean/URF/Foundation/GeneralRadiusEquivalence.lean) · [merged PR #621](https://github.com/inaciovasquez2020/urf-core/pull/621).

**Named proof:** `URF.EntropyBridge.Multiscale.radiusCycles_eq_boundedSupportCycleSpace`.

**Scope:** For finite simple graphs with a finite linearly ordered vertex type, coefficient field, and arbitrary natural radius `r`, the *span* of circulations supported in rooted induced radius-`r` balls agrees with the span of circulations supported on at most `2r+1` edges. This does **not** say each vector in the generated span has small support. Upstream records a permitted-axiom audit and integrated CI.

**Integration:** Compare with `FMT.Invariants.CycleSpace`, `FMT.Graph.BoundedRadius`, and `CSLIB.FMT.UnguardedFO.FiniteCycleEntropy`; only then consider a typed transport theorem. No dependency pin changes are authorized by this audit.

### C. Cycle-partition entropy minimax — ALREADY_PORTED; NO DUPLICATE

**Existing local source:** [`lean/CSLIB/FMT/UnguardedFO/CyclePartitionRadiusMinimax.lean`](../../lean/CSLIB/FMT/UnguardedFO/CyclePartitionRadiusMinimax.lean), imported from [`FMT.lean`](../../FMT.lean). Its header explicitly identifies a port from URF-Core PR #603.

**Local theorem:** `CSLIB.FMT.UnguardedFO.cyclePartition_radius_minimax_value`.

**Scope:** For an admissible disjoint-cycle family with `L ≤ N` and `max 3 (2r+2) ≤ L`, the minimum deterministic worst-case absolute entropy estimation error from the multiset of rooted radius-`r` neighborhoods is `((⌊N/L⌋-1) log |K|)/2` over the specified finite field. The proof is present in the local Lean module; this audit did not rerun its build or axiom printouts.

**Integration:** Preserve the existing port and existing `urf_core` pin. Do not add a second copy.

### D. Cycle-local rigidity universal claim — CORRECTED; NO PROMOTION

**Source:** [`cycle-local-rigidity`](https://github.com/inaciovasquez2020/cycle-local-rigidity) and its [mathematical correction](https://github.com/inaciovasquez2020/cycle-local-rigidity/blob/main/CORRECTION_2026-11-25.md).

The original universal formulations are explicitly refuted/superseded. Any bounded exhaustive checks must remain labelled `COMPUTATION_PASS` only for their enumerated range and exact hypotheses, independently of their historical manuscript claims. A counterexample-focused future FMT example could be useful, but **no universal CLR theorem** may be imported from this source.

### E. U16 arbitrary-length Pachner defect barrier — VERIFIED UPSTREAM, OUT OF FMT SCOPE

**Canonical source:** [`poincare-new-derivation`, merged PR #224](https://github.com/inaciovasquez2020/poincare-new-derivation/pull/224), [merge commit `4718ad8`](https://github.com/inaciovasquez2020/poincare-new-derivation/commit/4718ad86c1cd00682099b506b744c84da177f1ad), and [load-bearing theorem source](https://github.com/inaciovasquez2020/poincare-new-derivation/blob/4718ad86c1cd00682099b506b744c84da177f1ad/lean/Poincare/U16ExactBarrier/U16UnconditionalLowerBound.lean).

**Named proofs:** `Poincare.U16ExactBarrier.initial_cap364_lower_bound` and `initial_cap364_no_descent`.

**Exact claim:** For the encoded initial U16 triangulation (`PhiSupport = 352`), every finite `BoundedPath 364 initial L` has `PhiSupport L ≥ 352`. Path length is unrestricted; the defect ceiling and the specified certified move relation are essential hypotheses. The upstream 24-module integration passed the native 8,528-job Lake build and 28/28 remote CI checks; four load-bearing declarations were audited with only `propext`, `Classical.choice`, and `Quot.sound`. Upstream production tree: `66edd7771f362add0be59f8b8b4d78a5abb296c4`.

**Strict boundary:** The exact barrier height 16 has finite computational evidence (`COMPUTATION_PASS`), but its upper-bound witness is not yet fully certified in Lean. Global Poincaré descent and the independent global derivation remain **OPEN**. This is not an FMT theorem, not a theorem of `cslib-fmt`, and not evidence that it solves a Clay problem.

**Placement:** Keep the Lean proof in `poincare-new-derivation`. It can be cited in cross-disciplinary discussions of finite-state versus arbitrary-length reasoning; do not import its 24 modules into the FMT public API. Its mathlib pin differs from this repository's pinned mathlib.

### F. `pachner-invariant` — SEPARATE CORRECTION, NO TRANSFER

The [source repository](https://github.com/inaciovasquez2020/pachner-invariant) explicitly corrects an unrestricted raw-list vertex-degree target and leaves the proposed repair/open regularity bridge unresolved. No graph-invariant equivalence or U16 theorem is inferred from this repository's use of triangulation moves.

## Compatibility and status guards

- **No direct cross-repository imports added.** Similar vocabulary (graph locality, obstruction, rigidity, entropy) is not a proof of equivalence between mathematical interfaces.
- **No `lakefile.lean`, `lake-manifest.json`, toolchain, public API, formal theorem statement, or verifier modified.** The URF-Core and Poincaré repositories use distinct pinned dependency surfaces.
- **Current FMT frontier remains OPEN:** a non-reflexive `LocalPointedBackAndForth` witness for distinct assignments independent of a global automorphism; a standard Gaifman-locality theorem is not established here.
- **No new formal validation is asserted by this documentation-only PR (separate proof PR #200 is verified):** `CSLIB_FRESH_BUILD := NOT_RUN`; `CSLIB_NEW_THEOREMS := 0`; `CROSS_REPO_IMPORT_COMPATIBILITY := NOT_RUN`; `INDEPENDENT_NOVELTY_REVIEW := OPEN`.
- **No publication, endorsement, or broad external adoption claim:** source repositories retain their own audit boundaries. The documentation file is an adoption-fit inventory, not a new mathematical result.

## Next mathematical integration target

The typed FO^3 bridge is complete in PR #200. The next candidate is B: compare the radius-local cycle span theorem with the pinned FMT and URF interfaces before proposing a typed transport. This remains NOT_IMPORTED.

**Disposition:** Documentation-only cross-repository pointer. U16 theorem remains in its canonical upstream repository.
