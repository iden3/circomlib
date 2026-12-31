pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";
include "../../circuits/binsub.circom";

// The widest BinSub: 252 bits in bn128 and 253 in bls12381.
component main = BinSub(maxbits() - 2);
