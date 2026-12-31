# CircomLib/Circuits

Circuit templates for standard operations and cryptographic primitives, written in
[circom](https://github.com/iden3/circom).

Requires **circom 2.3.0 or later**. Every file declares `pragma circom 2.3.0` and a
`pragma prime` directive (`generic`, or the primes the file works for), which circom
supports from 2.3.0. The library also uses buses (circom 2.2.0) and tags (2.1.x).

## Where the specifications live

Each template is specified in a comment directly above it, in the form

```
/*
*** TemplateName(params): what the template does
        - Inputs:  in  -> what it is, and which tags it requires
        - Outputs: out -> what it is, and which tags it satisfies

    Example: ...
*/
```

That comment is the reference for the template: what it computes, what it assumes
about its inputs, and what it guarantees about its outputs. This file only indexes
what exists and where.

## Tags

A tag records a property of a signal. The compiler propagates tags but does not
check them, so a tag is an assumption at the point where it is required and an
obligation at the point where it is granted. To attach one to a signal that does
not carry it yet, pass the signal through the matching template in
`tags-managing.circom`, which adds the constraints that make the property hold.

| Tag              | Meaning                                                    |
| ---------------- | ---------------------------------------------------------- |
| `binary`         | `0 <= in <= 1`                                             |
| `maxbit`         | `0 <= in <= 2**in.maxbit - 1`                              |
| `maxvalue`       | `0 <= in <= in.maxvalue`                                   |
| `minvalue`       | `in >= in.minvalue`                                        |
| `max_abs`        | `-in.max_abs <= in <= in.max_abs`                          |
| `unique`         | the bits of a `BinaryNumber` represent a value below `p`   |
| `babyedwards`    | `a*x^2 + y^2 = 1 + d*x^2*y^2`, with the `a` and `d` of the curve (see [Field](#field)) |
| `babymontgomery` | `B*y^2 = x^3 + A*x^2 + x`, with `A = 2(a+d)/(a-d)` and `B = 4/(a-d)` |

Tags on the inputs of the `main` component are assumed, never checked. A circuit
whose `main` takes untrusted input must therefore add the checks itself, as the
wrappers under `test/circuits` do.

## Buses

`buses.circom` groups signals that travel together:

| Bus               | Fields                                |
| ----------------- | ------------------------------------- |
| `Point()`         | `x`, `y`                              |
| `BinaryPoint(n)`  | `binY[n]`, `signX`, both `binary`     |
| `BinaryNumber(n)` | `bits[n]`, `binary`                   |

`smt/smtbuses.circom` adds `SMTVerifierState()` and `SMTProcessorState()` for the
state machines of the sparse Merkle tree circuits.

## `binnums/`: `BinaryNumber` wrappers

`binnums/` gives a `BinaryNumber(n)` interface to every template that takes or returns a
number as an array `signal {binary} x[n]`. Each one is a wrapper `T_bin` around the
template `T` of this directory: it has the same parameters and ports, except that those
arrays are `BinaryNumber(n)` buses (bit `i` is `x.bits[i]`, tagged `binary`). A wrapper
only connects its buses to the arrays of `T`, so it has exactly the constraints of `T`,
and every fix to `T` applies to it.

| Area                  | Wrappers                                                                           |
| --------------------- | ---------------------------------------------------------------------------------- |
| Gates and arithmetic  | `MultiAND_bin`, `BinSum_bin`, `BinSub_bin`                                         |
| Multiplexers          | `Mux2_bin`..`Mux4_bin`, `MultiMux2_bin`..`MultiMux4_bin` (selector `s`)            |
| Bits                  | `AliasCheck_bin`, `CompConstant_bin`, `Sign_bin`, `BinaryCheckArray_bin` (output) |
| Scalar multiplication | `EscalarMul_bin`, `EscalarMulWindow_bin`, `EscalarMulAny_bin`, `EscalarMulAnyOrUnit_bin`, `SegmentMulAny_bin`, `EscalarMulFix_bin`, `SegmentMulFix_bin`, `WindowMulFix_bin` |
| Pedersen and EdDSA    | `Pedersen_bin`, `Segment_bin`, `Window4_bin` (`Pedersen_bin` also in `pedersen_old`), `EdDSAPedersenVerifier_bin` (`msg`, in both versions) |
| SHA-256               | `Sha256_bin`, `Sha256compression_bin`, `Ch_t_bin`, `Maj_t_bin`, `Xor3_bin`, `RotR_bin`, `ShR_bin`, `SmallSigma_bin`, `BigSigma_bin`, `SigmaPlus_bin`, `T1_bin`, `T2_bin`, `H_bin`, `K_bin` |
| SMT                   | `SMTLevIns_bin` (`levIns`), `SMTProcessor_bin` and `SMTProcessorSM_bin` (`fnc`)    |

`binnums/` has the same layout as this directory: `binnums/X.circom` includes `X.circom`
and holds the wrappers of its templates, so a circuit can include files from both
directories. `Sign_bin` is the one wrapper that asks for more than its template: its
input needs the bus tag `unique`, as `Num2Bin(maxbits())` grants it.
The conversions between numbers and buses are `Num2Bin`, `Bin2Num` and `Num2BinNeg`,
in `binnum.circom`.

The tests are in `test/binnums/`, over the circuits of `test/circuits/binnums/`.

## Field

Some files work over any prime and some need one of the two supported curves. The curve is not
a parameter of the templates: it is the one whose scalar field circom compiles for.

| circom option        | Field (`maxbits()`)             | Embedded curve | `a`      | `d`               | Order of the prime subgroup |
| -------------------- | ------------------------------- | -------------- | -------- | ----------------- | --------------------------- |
| `-p bls12381`        | BLS12-381 scalar field (255)    | Jubjub         | `-1`     | `-(10240/10241)`  | 252 bits                    |
| `-p bn128` (default) | BN254 scalar field (254)        | Baby Jubjub    | `168700` | `168696`          | 251 bits                    |

bn128 (BN254) is not considered safe anymore: use `bls12381` for new circuits. circom compiles for
bn128 when no prime is given and a library cannot warn at compile time.

`curves.circom` has all the parameters (`CURVE_ID()`, `BABYJUB_A()`, `BABYJUB_D()`,
`BABYJUB_MONT_A()`, `BABYJUB_MONT_B()`, `BABYJUB_SUBORDER()`, `BABYJUB_BASE8()`,
`PEDERSEN_BASES()`). They are the ones of [circomlibjs](https://github.com/iden3/circomlibjs)
0.3.0 for `"bn128"` and `"bls12381"`. `CURVE_ID()` fails at compile time for any other prime.

Each file says what it needs at the top; the summary is:

- **Any prime field**: `aliascheck`, `binsub`, `binsum`, `bitify`, `binnum`, `comparators`,
  `gates`, `mux1`–`mux4`, `switcher`, `tags-managing`. These derive every size from the
  field through `maxbits()` and `nbits()`; verified by compiling them for `bn128`,
  `bls12381` and `goldilocks`, where `AliasCheck` takes 254, 255 and 64 inputs.
- **bn128 or bls12381**: `babyjub`, `eddsapedersen`, `eddsapedersen_old`, `eddsaposeidon`,
  `montgomery`, `pedersen`, `pedersen_old`, `pointbits`, and everything under
  `escalarmul/`. They work on the embedded curve of the field, with the same template and tag
  names for both. Where a width is the number of bits of a field element they use `maxbits()`:
  a packed point is a `BinaryPoint(maxbits())`.
- **Poseidon** (bn128 or bls12381): the round constants are generated for a prime and the round
  numbers chosen for its security level, so each field has its own constants:
  `poseidon_constants` and `poseidon_constants_old` for bn128, `poseidon_constants_bls12381` and
  `poseidon_constants_old_bls12381` for bls12381. The round numbers are the same. The same holds
  for the `smt/` circuits built on it. `tools/poseidon_generate_constants.js` writes the files of
  bls12381 from the tables of circomlibjs and checks the ones of both fields against them.
- `sha256/` works on binary signals and has no field dependence.

## Index

### Numbers and bits

| File            | Provides                                                                                     |
| --------------- | -------------------------------------------------------------------------------------------- |
| `bitify`        | `Num2Bits(n)`, `Num2Bits_strict()`, `Bits2Num(n)`, `Bits2Num_strict()`, `Num2BitsNeg(n)`, and the functions `maxbits()`, `nbits(a)` |
| `binnum`        | `Num2Bin(n)`, `Bin2Num(n)`, `Num2BinNeg(n)` — the same conversions over the `BinaryNumber` bus |
| `aliascheck`    | `AliasCheck()` — the bits represent a value below `p`                                          |
| `binsum`        | `BinSum(n, ops)`                                                                               |
| `binsub`        | `BinSub(n)`                                                                                    |

### Comparison and logic

| File            | Provides                                                                                     |
| --------------- | -------------------------------------------------------------------------------------------- |
| `comparators`   | `IsZero()`, `IsEqual()`, `ForceEqualIfEnabled()`, `LessThan(n)`, `LessEqThan(n)`, `GreaterThan(n)`, `GreaterEqThan(n)`, `Sign()`, `CompConstant(n, ct)` |
| `gates`         | `XOR()`, `AND()`, `OR()`, `NOT()`, `NAND()`, `NOR()`, `MultiAND(n)`                            |
| `switcher`      | `Switcher()`                                                                                   |
| `mux1`          | `Mux1()`, `MultiMux1(n)`                                                                       |
| `mux2`          | `Mux2()`, `MultiMux2(n)`                                                                       |
| `mux3`          | `Mux3()`, `MultiMux3(n)`                                                                       |
| `mux4`          | `Mux4()`, `MultiMux4(n)`                                                                       |

### Tags

| File             | Provides                                                                                    |
| ---------------- | ------------------------------------------------------------------------------------------- |
| `tags-managing`  | `BinaryCheck()`, `BinaryCheckArray(n)`, `MaxbitCheck(n)`, `MaxbitCheckArray(n, m)`, `MaxValueCheck(ct)`, `MinValueCheck(ct)`, `MinMaxValueCheck(ct1, ct2)`, `MaxAbsValueTagCheck(n)` |

### Baby Jubjub and Jubjub

[Baby Jubjub](https://github.com/barryWhiteHat/baby_jubjub) is the twisted Edwards
curve `168700*x^2 + y^2 = 1 + 168696*x^2*y^2` over the BN254 scalar field.
Jubjub is the twisted Edwards curve `-x^2 + y^2 = 1 - (10240/10241)*x^2*y^2` over the
BLS12-381 scalar field. These templates work on the one of the field of the circuit.

| File                          | Provides                                                                     |
| ----------------------------- | ----------------------------------------------------------------------------- |
| `curves`                      | the functions with the parameters of the curve: `CURVE_ID()`, `BABYJUB_A()`, `BABYJUB_D()`, `BABYJUB_MONT_A()`, `BABYJUB_MONT_B()`, `BABYJUB_SUBORDER()`, `BABYJUB_BASE8()`, `PEDERSEN_BASES()` |
| `babyjub`                     | `BabyAdd()`, `BabyDbl()`, `BabyCheck()`, `BabyPbk()`                           |
| `montgomery`                  | `Edwards2Montgomery()`, `Montgomery2Edwards()`, `MontgomeryAdd()`, `MontgomeryDouble()`, `MontgomeryBabyCheck()` |
| `pointbits`                   | `Bits2Point_Strict()`, `Point2Bits_Strict()`, and the function `sqrt(n)`       |
| `escalarmul/escalarmul`       | `EscalarMul(n, base)`, `EscalarMulWindow(base, k)`                             |
| `escalarmul/escalarmulany`    | `EscalarMulAny(n)` and its parts `SegmentMulAny(n)`, `BitElementMulAny()`, `MultiplexorEdwards2()`, `MultiplexorMontgomery2()` |
| `escalarmul/escalarmulfix`    | `EscalarMulFix(n, BASE)` and its parts `SegmentMulFix(nWindows)`, `WindowMulFix()` |
| `escalarmul/escalarmulw4table`| the functions `EscalarMulW4Table(base, k)`, `pointAdd(x1, y1, x2, y2)`         |

`EscalarMulAny` assumes its point is in the prime order subgroup and is not the
identity. No tag expresses that, so the caller is responsible for it.

### Hashes

| File                   | Provides                                                                            |
| ---------------------- | ------------------------------------------------------------------------------------ |
| `poseidon`             | `Poseidon(nInputs)`, `PoseidonEx(nInputs, nOuts)`, constants in `poseidon_constants` and `poseidon_constants_bls12381` |
| `poseidon_old`         | `Poseidon(nInputs)`, the unoptimized formulation, constants in `poseidon_constants_old` and `poseidon_constants_old_bls12381` |
| `pedersen`             | `Pedersen(n)`, built from `Segment(nWindows)` and `Window4()`                          |
| `pedersen_old`         | `Pedersen(n)`, the previous formulation                                                |
| `sha256/sha256`        | `Sha256(nBits)`, with `Sha256compression()` and the round templates beside it          |
| `sha256/sha256_2`      | `Sha256_2()` — two field elements to one                                               |

`poseidon` and `poseidon_old` define the same template name, as do `pedersen` and
`pedersen_old`, so a circuit includes one or the other, never both.

The round functions these are built from are not meant to be instantiated directly:
`Sigma()`, `Ark(t, C, r)`, `Mix(t, M)`, `MixLast(t, M, s)` and `MixS(t, S, r)` for
Poseidon; `Window4()` and `Segment(nWindows)` for Pedersen; and, under `sha256/`,
`Ch_t(n)`, `Maj_t(n)`, `Xor3(n)`, `RotR(n, r)`, `ShR(n, r)`, `SmallSigma(ra, rb, rc)`,
`BigSigma(ra, rb, rc)`, `SigmaPlus()`, `T1()`, `T2()` and the constant tables
`H(x)`, `K(x)`. `sha256/main.circom` is a worked example with its own `main`
component rather than a template to include.

### Signatures

| File                 | Provides                                                                    |
| -------------------- | ---------------------------------------------------------------------------- |
| `eddsapedersen`      | `EdDSAPedersenVerifier(n)` — EdDSA over Baby Jubjub or Jubjub with the Pedersen hash |
| `eddsapedersen_old`  | `EdDSAPedersenVerifier(n)`, the previous formulation                          |
| `eddsaposeidon`      | `EdDSAPoseidonVerifier()` — the same protocol with the Poseidon hash          |

### Sparse Merkle tree

An implementation of [sparse Merkle trees](https://ethresear.ch/t/optimizing-sparse-merkle-trees/3751).

| File                    | Provides                                    |
| ----------------------- | ------------------------------------------- |
| `smt/smtverifier`       | `SMTVerifier(nLevels)` — inclusion and exclusion proofs |
| `smt/smtprocessor`      | `SMTProcessor(nLevels)` — insert, update, delete         |
| `smt/smtverifierlevel`  | `SMTVerifierLevel()`                        |
| `smt/smtverifiersm`     | `SMTVerifierSM()`                           |
| `smt/smtprocessorlevel` | `SMTProcessorLevel()`                       |
| `smt/smtprocessorsm`    | `SMTProcessorSM()`                          |
| `smt/smtlevins`         | `SMTLevIns(nLevels)`                        |
| `smt/smthash_poseidon`  | `SMTHash1()`, `SMTHash2()`                  |
| `smt/smtbuses`          | `SMTVerifierState()`, `SMTProcessorState()` |
