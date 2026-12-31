# Changes

## 3.0.1

- **`EdDSAVerifier` and `Bits2Point_Strict` no longer check that their inputs are bits.** 3.0.0
  added these checks. Like the other templates that take bits, they assume that their inputs are
  arrays of bits: `msg`, `A`, `R8` and `S` in `EdDSAVerifier`, and the encoding of the point in
  `Bits2Point_Strict`. The circuit that uses them must make sure of it, for example by taking them
  from `Num2Bits`.
- **The R1CS of both templates changes with respect to 3.0.0**, and so does the R1CS of every
  circuit that uses them, which needs new keys. `Bits2Point_Strict` has `maxbits()` constraints
  less, and `EdDSAVerifier` three times that: 762 in bn128 and 765 in bls12381. The other templates
  keep the R1CS of 3.0.0.

## 3.0.0

This release adds the BLS12-381 scalar field, with the Jubjub curve, to the circuits that use the
embedded curve or Poseidon. It requires circom 2.3.0 and removes MiMC. It also has fixes that
change the R1CS of some templates, including for bn128.

### Upgrading

1. Use circom 2.3.0 or later. Every file now starts with `pragma circom 2.3.0`, so older compilers
   reject the files.
2. Choose the prime. circom 2.3.0 compiles for `bls12381` when no prime is given, and the circuits
   take the curve from the prime (see below). To keep building the bn128 version of a circuit, pass
   `-p bn128`. Without it, the same source compiles to the BLS12-381 version.
3. Replace MiMC with Poseidon: `EdDSAPoseidonVerifier` instead of `EdDSAMiMCVerifier` and
   `EdDSAMiMCSpongeVerifier`, and `smt/smthash_poseidon.circom` instead of
   `smt/smthash_mimc.circom`.
4. If the circuit uses any template in [R1CS changes for bn128](#r1cs-changes-for-bn128), its
   R1CS is different, so generate new proving and verification keys.
5. If you use `poseidon_old.circom`, its output changes, because 2.0.5 computed a wrong hash
   (see [Fixes](#fixes)).
6. For bls12381, compute the values outside the circuit with circomlibjs 0.3.0 or later and the
   curve name, for example `buildPoseidon("bls12381")` or `buildBabyjub("bls12381")`.

### Breaking changes

- **circom 2.3.0 is required.** Every file declares `pragma circom 2.3.0` and a `pragma prime`
  directive:
  - `bn128, bls12381` in the files of the curves and Poseidon (`babyjub`, `montgomery`,
    `pointbits`, `escalarmul*`, `pedersen*`, `eddsa`, `eddsaposeidon`, `poseidon*`, `curves`,
    `babyjub_params` and `smt/*`). These files no longer compile for other primes.
  - `generic` in the other files, which work for any prime.

  Compiling a file for a prime that its `pragma prime` does not declare is an error.
- **The curve and the Poseidon constants follow the prime.** With `-p bn128` the circuits use Baby
  Jubjub and the Poseidon constants of BN254, as before. With `-p bls12381`, the default of circom
  2.3.0, they use Jubjub and the Poseidon constants of the BLS12-381 scalar field. For any other
  prime, `CURVE_ID()` fails at compile time. Template names do not change: `BabyAdd`, `BabyPbk`,
  ... are also the Jubjub templates.
- **MiMC is removed.** Its constants were generated for bn128, so it only worked for that prime.
  These files are deleted, together with their tests:
  - `circuits/mimc.circom` (`MiMC7`, `MultiMiMC7`)
  - `circuits/mimcsponge.circom` (`MiMCSponge`, `MiMCFeistel`)
  - `circuits/smt/smthash_mimc.circom` (`SMTHash1`, `SMTHash2` on MiMC)
  - `circuits/eddsamimc.circom` (`EdDSAMiMCVerifier`)
  - `circuits/eddsamimcsponge.circom` (`EdDSAMiMCSpongeVerifier`)

  A circuit that includes any of these files no longer compiles.
- **Size limits are checked at compile time.** These instances compiled in 2.0.5 but gave circuits
  that do not work. They now fail with an `assert`:

  | Template | Condition |
  | --- | --- |
  | `Num2Bits(n)` | `n <= maxbits()` |
  | `Num2BitsNeg(n)` | `n <= maxbits() - 1` (253 in bn128, 254 in bls12381) |
  | `BinSum(n, ops)` | `n + nbits(ops) <= maxbits()` and the largest sum, `(2^n - 1) * ops`, is below the prime |
  | `BinSub(n)` | `n <= maxbits() - 2` (252 in bn128, 253 in bls12381) |
  | `LessThan(n)`, `LessEqThan(n)`, `GreaterThan(n)`, `GreaterEqThan(n)` | `n <= maxbits() - 2` (252 in bn128, as before; 253 in bls12381) |
  | `Sha256_2()` | `maxbits() > 216` |
  | `PoseidonEx(nInputs, nOuts)`, `Poseidon(nInputs)` | `1 <= nInputs <= 16` |

- **Widths that are the bits of a field element use `maxbits()`**: 254 in bn128 and 255 in
  bls12381. This applies to the inputs and outputs of `AliasCheck`, `CompConstant`, `Sign`,
  `Num2Bits_strict` and `Bits2Num_strict`. Nothing changes for bn128, but code that wires these
  templates with a hardcoded 254 must use `maxbits()` to compile for bls12381.

- **Full-width decompositions check aliasing.** When the bits of the result fill the field, two bit
  patterns can stand for the same value. These instances now include an `AliasCheck`, so only the
  one below the prime is valid, and their R1CS changes:
  - `Num2Bits(n)` with `n == maxbits()`. `Num2Bits_strict()` is now the same as
    `Num2Bits(maxbits())`.
  - `BinSum(n, ops)` when its output has `maxbits()` bits.

### New

- `circuits/curves.circom` has the parameters of each curve: `CURVE_ID()`, `BABYJUB_A()`,
  `BABYJUB_D()`, `BABYJUB_MONT_A()`, `BABYJUB_MONT_B()`, `BABYJUB_SUBORDER()`, `BABYJUB_BASE8()`
  and `PEDERSEN_BASES()`. They are the values that circomlibjs 0.3.0 uses for `"bn128"` and
  `"bls12381"`, so hashes, signatures and Merkle trees computed with circomlibjs match the
  circuits. Each Pedersen base comes from a 256-bit hash decoded as a point. In bn128, bit 254 of
  the hash is set to 0, because y has at most 254 bits in Baby Jubjub. In bls12381 the bit is
  kept, because y has 255 bits in Jubjub.
- `circuits/babyjub_params.circom`: `babyjub_a()`, `babyjub_d()`, `babyjub_generator()` and
  `babyjub_base8()`. They return the values of the curve the circuit is compiled for.
- Poseidon constants for the BLS12-381 scalar field: `poseidon_constants_bls12381.circom` and
  `poseidon_constants_old_bls12381.circom`. The number of rounds is the same as for bn128.
  `tools/poseidon_generate_constants.js` writes these files from the tables of circomlibjs and
  checks the constants of both fields against them.
- `maxbits()` in `bitify.circom`: the number of bits of the prime (254 in bn128, 255 in bls12381).
- `Decoder_strict(w)` in `multiplexer.circom`: like `Decoder`, but with no `success` output. Its
  constraints have no solution when `inp >= w`. `Multiplexer` now uses it.
- `AliasCheck` and `CompConstant` now work for any prime. For bn128, both give the same R1CS as in
  2.0.5.
- `sqrt()` in `pointbits.circom` computes its Tonelli-Shanks parameters from the field.
- Points are still encoded in 256 bits: the `maxbits()` bits of y, then zeros up to bit 254 (only
  bit 254 in bn128, none in bls12381), then the sign of x in bit 255. `Bits2Point_Strict`,
  `Point2Bits_Strict` and `EdDSAVerifier` use this encoding. For bn128 the encoding has not changed.
- Documentation in the source of `babyjub`, `montgomery`, `escalarmulany`, `escalarmulfix` and
  `pedersen`, including the limits of the Montgomery formulas and the bounds of the segments.

### Fixes

- **`poseidon_old.circom` computed a wrong hash.** It included the constants of the optimized
  Poseidon (`poseidon_constants.circom`) instead of `poseidon_constants_old.circom`, so its output
  did not match `Poseidon`. With bn128, `Poseidon(2)` of `[1, 2]` gave
  `0x1fca26e2d36b5056c747348f5c9dc71b5c29444e47f035f0b6e70137a7d71bd2` instead of
  `0x115cc0f5e7d690413df64c6b9662e9cf2a3617f2743245519e19607a4417189a`. It now uses the old
  constants and matches the reference implementation.
- **`Decoder(w)` was underconstrained.** Its outputs were only constrained by
  `out[i] * (inp - i) === 0`. So even when `inp < w`, a prover could set every output to 0 and
  `success` to 0. Each output now comes from an `IsZero`, so `inp` determines `out` and `success`:
  `success` is 1 when `inp < w` and 0 otherwise.
- **`EdDSAVerifier` and `Bits2Point_Strict` did not check that their inputs were bits.** If the
  circuit that used `EdDSAVerifier` did not check the bits of `S` either, a prover could forge a
  signature for any public key. `EdDSAVerifier` now checks `S`, and `Bits2Point_Strict` checks the
  encoding of the point, which covers `A` and `R8`. The caller must still check the bits of `msg`.
- **`EscalarMulFix(n, BASE)` used 249-bit segments while counting 246-bit ones.** Because of this,
  `n` = 247 to 249 did not compile. Also, 249-bit segments go beyond the safety bound of
  `SegmentMulFix`, so some scalars had no valid witness. Segments now have 246 bits. This also
  affects `BabyPbk`, `EdDSAVerifier` and `EdDSAPoseidonVerifier`.
- **`EscalarMulAny(n)` did not compile when its last segment had one bit**: `n` = 1, 149, 297, ...
  (`n mod 148 == 1`). A one-bit segment is now handled separately.
- **`Num2BitsNeg(n)` did not return the bits of `2^n - in` when `2^n >= p`** (`n = 254` in bn128).
  `2^n` was reduced, so it returned `(2^n mod p) - in`, and it failed to generate a witness for
  `in = 0`. These widths are now refused at compile time (see the size limits above). The R1CS of
  the widths that are still accepted does not change.
- **`nbits(a)` in `binsum.circom` did not work for large values** such as `p - 1`, because it
  multiplied in the field. It now uses shifts. Small values give the same results, and this fix
  does not change the R1CS of `BinSum`. The function is now in `bitify.circom`, which
  `binsum.circom` includes.
- **`SMTVerifier` no longer decomposes `oldKey`.** The `Num2Bits_strict` it used for this was never
  read. Each verifier now has fewer constraints.
- **`sha256/main.circom`** (an example) fed `a` into both inputs of `Sha256_2`. Its second input is
  now `b`.

### R1CS changes for bn128

The R1CS of these templates also changes when compiling for bn128, and so does the R1CS of every
circuit that uses them:

- `Decoder` and `Multiplexer`
- `EscalarMulFix(n, BASE)` with `n > 246`, and so `BabyPbk`
- `EdDSAVerifier` and `EdDSAPoseidonVerifier`
- `Bits2Point_Strict`
- `Poseidon` of `poseidon_old.circom`
- `SMTVerifier`
- `Num2Bits(254)` and `BinSum(n, ops)` with an output of 254 bits

The alias check is now inside `Num2Bits`, so `Num2Bits_strict`, `Point2Bits_Strict` and
`SMTProcessor` keep an equivalent R1CS, but with the constraints or the wires in a different
order. Circuits that use them also need new keys.

For bn128, the other templates keep the R1CS of the previous version.
