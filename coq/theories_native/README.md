Requires the native Coq + mathcomp toolchain (opam switch `libertad-coq`), not part of the jsCoq/WASM bundle, author-time verification only.

## AntisymmetricPurelyImaginary.v (added 2026-08-22)

Proves `antisym_eigenvalue_purely_imaginary`: eigenvalues of a real antisymmetric
matrix are purely imaginary (`Re a = 0`) — the foundational fact Proposición 14(iv)'s
`±iμ_k` claim needs, never mechanized anywhere in this project before. Elementary
proof (no spectral decomposition): one eigenvector, `dot := Σᵢ vᵢ·v̄ᵢ > 0` since
`v≠0`, and a double-sum-index swap using only antisymmetry and that real entries
equal their own conjugate. 0 `Admitted`, 3 `Qed`.

**Extra dependency, this file only**: `rocq-mathcomp-real-closed` (installed
2026-08-22 into the `libertad-coq` switch specifically for this file — no other
native file here needs it). It provides `complex.v`'s `R[i]` construction over any
`rcfType`; since `Coq.Reals.R` is already registered as an `rcfType` via
`Rstruct.v`, `R[i]` here is a genuine `numClosedFieldType` — the complex-number
support `mathcomp/algebra/spectral.v`'s eigenvalue theory (`eigenvalue_closed`
etc.) needs, and which the WASM/jsCoq bundle can never provide (no complex
numbers at all — confirmed against `PsdRepeller.v`'s own header before deciding
to install this).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad AntisymmetricPurelyImaginary.v`.

## SymmetricRealEigenvalues.v (added 2026-08-22)

Direct companion, same session: `sym_eigenvalue_real` proves eigenvalues of a real
symmetric matrix are real (`a^* = a`) — the next concrete piece Proposición 14(iv)
needs on the way to `S_J^{-1/2}` (a real spectral decomposition needs real eigenvalues
first). Same technique as `AntisymmetricPurelyImaginary.v`, sign flipped (symmetric
`Ac i j = Ac j i` instead of antisymmetric `= -Ac j i` makes the double-sum swap give
`a^*·dot = +a·dot` instead of `= -a·dot`). Compiled clean on the first attempt after
the antisymmetric file's proof shape was already worked out. 0 `Admitted`, 3 `Qed`.
Same extra dependency (`rocq-mathcomp-real-closed`), same non-WASM status.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad SymmetricRealEigenvalues.v`.

## HermitianSquareRootExists.v (added 2026-08-22)

Third piece, same session, this one built directly on mathcomp's OWN spectral theorem
(`mathcomp/algebra/spectral.v`'s `orthomx_spectralP`/`spectralmx`/`spectral_diag`,
already proven in the library, not re-derived) rather than hand-rolled algebra. For
`S` real symmetric, embedded as `Sc`, constructs `Sc_half` with `Sc_half *m Sc_half =
Sc` (`Sc_half_sqr`, unconditional — `sqrtc`'s squaring identity needs no positivity)
and, given `D`'s entries nonneg (`SDge0`, matching `S` positive-semidefinite),
`Sc_half \is hermsymmx` (`Sc_half_hermsym`). 0 `Admitted`, 6 `Qed`.

**Honest scope, stated in the file's own header**: this is NOT yet the `S_J^{-1/2}`
Proposición 14(iv) needs — Hermitian is not real. `Sc_half`'s conjugate-transpose
equals itself; that does not mean its imaginary part vanishes. Genuine realness needs
the classical real spectral theorem (real orthonormal eigenbasis, typically via a
Rayleigh-quotient compactness argument) — strictly more machinery than pure algebra,
not attempted here.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad HermitianSquareRootExists.v`.

## RealEigenvectorExists.v (added 2026-08-22)

Fourth piece, same session. `HermitianSquareRootExists.v`'s header predicted this would
need real analysis (a Rayleigh-quotient compactness argument) — **that prediction was
wrong**, corrected here rather than left standing: `real_eigenvector_exists` proves a
real symmetric matrix `S` has a genuine real eigenvector, via a purely algebraic
argument. Take any (complex) eigenvector `v` of `Sc` for its real eigenvalue `a0`
(existence: mathcomp's `eigenvalue_closed`; realness of `a0`: this session's technique
from `SymmetricRealEigenvalues.v`, re-derived inline as `sc_eigval_real` to stay
self-contained). Write `v = u + i*w` via real/imaginary parts (`rvRe`/`rvIm`, entrywise
`complex.Re`/`complex.Im`). Since `Sc` is real and `a0` is real, matching real and
imaginary parts of `v *m Sc = a0 *: v` gives **both** `u *m S = a0 *: u` **and**
`w *m S = a0 *: w` as genuine real equations (`real_eigenvector_exists`'s core lemma,
`Hueq`). Since `v ≠ 0`, `u` and `w` can't both be zero — whichever is nonzero is the real
eigenvector. No compactness, no derivatives, no Lagrange multipliers — the same
real/imaginary-part-extraction style `AntisymmetricPurelyImaginary.v` and
`SymmetricRealEigenvalues.v` already used, one level up. 0 `Admitted`, 6 `Qed`.

**Honest scope, updated**: this gives ONE real eigenvector per real eigenvalue, not a
full orthonormal eigenbasis. The genuine real spectral theorem (needed for `S_J^{-1/2}`
itself) still needs an inductive argument — peel off this eigenvector, restrict to its
orthogonal complement (S-invariant since S is symmetric — a standard fact, not yet
formalized here), recurse on dimension `n-1`. Not attempted in this file. But the piece
that looked hardest (finding *a* real eigenvector at all) turned out to be pure algebra,
not analysis — the remaining induction is comparatively standard, mechanical work.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad RealEigenvectorExists.v`.

## OrthogonalComplementInvariant.v (added 2026-08-22)

Fifth piece, same session — the structural fact that makes an induction-based real
spectral theorem legal in the first place. `orthogonal_complement_invariant`: for `S`
real symmetric and `u` a real eigenvector (`u *m S = a0 *: u`, from
`RealEigenvectorExists.v`), any `x` orthogonal to `u` (standard real inner product,
`dotv x u = 0`) has `x *m S` ALSO orthogonal to `u` — i.e. `S` maps `u`'s orthogonal
complement into itself, so restricting `S` there gives a well-defined symmetric operator
one dimension down (the recursive step a full spectral theorem needs). Pure algebra:
transpose the eigen-equation using `S` symmetric, no induction machinery assembled yet.
0 `Admitted`, 3 `Qed`, compiled in two rounds (fastest of the five files this session —
no complex-number notation traps, since this file is pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency unlike the other four).

**Honest scope**: this is the key LEMMA the induction needs, not the induction itself.
Assembling the full real spectral decomposition (recurse on `n-1` via this complement,
Gram-Schmidt orthonormalize, build the eigenbasis) is not attempted here.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad OrthogonalComplementInvariant.v`.
