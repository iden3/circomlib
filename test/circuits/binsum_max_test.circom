pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/bitify.circom";
include "../../circuits/binsum.circom";

// The largest sum is just below the prime: 3 * (2^252 - 1) in bn128 and 7 * (2^252 - 1) in
// bls12381. out takes maxbits() bits and goes through the alias check.
component main = BinSum(252, maxbits() == 254 ? 3 : 7);
