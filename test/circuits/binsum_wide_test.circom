pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/bitify.circom";
include "../../circuits/binsum.circom";

// Must not compile: 7 * (2^251 - 1) in bn128 and 15 * (2^251 - 1) in bls12381 are above the
// prime, so the sum would be taken mod p.
component main = BinSum(251, maxbits() == 254 ? 7 : 15);
