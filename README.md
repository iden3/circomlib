# CircomLib

## Description

- This repository contains a library of circuit templates. 
- All files are copyrighted under 2018 0KIMS association and part of the free software [circom](https://github.com/iden3/circom) (Zero Knowledge Circuit Compiler). 
- You can read more about the circom language in [the circom documentation webpage](https://docs.circom.io/).

## Organisation

This respository contains 3 folders:
- `circuits`: it contains the implementation of different cryptographic primitives in circom language.
- `doc`: it contains some circuit schemes in ASCII (must be opened with Monodraw, an ASCII art editor for Mac).
- `test`: tests.

A description of the specific circuit templates for the `circuit` folder will be soon updated.

## Requirements

circom 2.3.0 or later. Every file declares `pragma circom 2.3.0` and a `pragma prime` directive:
`pragma prime generic` in the files that work for any prime, and the list of primes in the others
(`bn128, bls12381` for the curve and Poseidon files, `bn128` for the MiMC ones). circom supports
`pragma prime` from 2.3.0, and an older compiler rejects the files because of the version in their
pragma. Compiling a file for a prime that its `pragma prime` does not declare is an error.

## Curves

The circuits that work on an elliptic curve or with the Poseidon hash support two curves. There is
nothing to configure in the circuits: the curve is the one whose scalar field circom compiles for.

| circom option         | Field of the circuit        | Embedded curve of `babyjub`, `eddsa*`, `pedersen`, ... |
| --------------------- | --------------------------- | ------------------------------------------------------- |
| `-p bls12381` (default) | BLS12-381 scalar field    | Jubjub                                                   |
| `-p bn128`            | BN254 scalar field          | Baby Jubjub                                              |

```
circom circuit.circom --r1cs --wasm -p bls12381
```

- **bn128 (BN254) is not considered safe anymore. Use `bls12381` for new circuits.** circom 2.3.0
  compiles for bls12381 when no prime is given, and warns when it compiles for bn128.
- The templates keep the names of Baby Jubjub (`BabyAdd`, `BabyPbk`, ...) for both curves.
- The parameters of each curve are in `circuits/curves.circom`. They are the same ones that
  [circomlibjs](https://github.com/iden3/circomlibjs) uses for `"bn128"` and `"bls12381"`, so the
  values computed with that library (hashes, signatures, Merkle trees) match the circuits.
  `circuits/babyjub_params.circom` keeps its functions, which return the values of the curve.
- Where a width is the number of bits of a field element the circuits use `maxbits()`: 254 for
  bn128 and 255 for bls12381. This is the case of `AliasCheck`, `CompConstant`, `Sign`,
  `Num2Bits_strict` and `Bits2Num_strict`. A point is still encoded in 256 bits: the bits of y,
  then zeros up to bit 254 (only bit 254 in bn128, none in bls12381), and the sign of x in bit 255.
- With any other prime the circuits of the curves and Poseidon fail to compile: their `pragma prime`
  does not declare it, and `CURVE_ID()` fails as well. The circuits that do
  not depend on a curve (bits, comparators, gates, multiplexers, SHA-256) work for any prime.
- The constants of MiMC (`mimc`, `mimcsponge`, `smt/smthash_mimc`) were generated for bn128, so
  these files, and `eddsamimc` and `eddsamimcsponge`, declare `pragma prime bn128` and only
  compile for bn128.

## Tests

```
npm test
```

runs every test once for each curve. `CIRCOMLIB_TEST_CURVES=bls12381 npm test` runs only the ones of a curve.
