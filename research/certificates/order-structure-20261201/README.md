# Verified order-structure checkpoint — 2026-12-01

Status: LEAN_VERIFIED (isolated source compilation on GitHub Actions Linux), 14 target declarations, all axiom reports allowed. 12 new CSLIB-FMT declarations plus two Chronos declarations replayed. No Mac build or default-library import is claimed. Mathematical priority unconfirmed.

Source revision: c070e39bcf3d3dc8aa6bfc6e72df1c4bc39a4af3
CI run: https://github.com/inaciovasquez2020/cslib-fmt/actions/runs/46576924897
Job: 142401617701
Artifact: 15452876898
Original ZIP SHA256: 4e5228e401ea29a24fd90c303944001768e8fd9baea164d608f27e56dce9c036

All 16 original artifact files were independently compared byte-for-byte by their Git blob identities after ZIP digest and candidate SHA256 verification. ChainAntichain.lean and PivotalIdealEquivalence.lean are additionally copied from the exact audited revision; their source hashes are recorded in source.sha256. The original audit RESULT.txt is preserved verbatim and describes the state at audit time.

The repaired LowerSetFibers.lean differs from the old candidate in exactly three binder-order swaps (see repair.diff). No theorem statements or assumptions were changed. Each prefix was compiled before the next correction. All three final modules compiled separately with Lean 4.30.0-rc1, Mathlib 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7, and all ten dependency pins checked. Allowed axioms: propext, Classical.choice, Quot.sound. The three intermediate prefix sources and logs are historical receipts, not extra independent theorem counts or import targets.

The original research files and workflows remain unchanged. This checkpoint is outside the old candidate workflow trigger path. It is not an import into FMT or CSLIB, a merge to main, or an external submission. Reproduce the full staged verification using the workflow at the audited revision. A later library promotion requires separate approval and an integration build.
