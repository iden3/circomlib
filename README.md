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

`circuits/poseidon.circom` is the BN254 Poseidon hash. `circuits/poseidon_bls12_381.circom` is the same optimized permutation over the BLS12-381 scalar field, with Poseidon255 constants for 1 to 16 inputs. Include that file instead of `poseidon.circom` and compile with `circom --prime bls12381`. The template names are unchanged.
