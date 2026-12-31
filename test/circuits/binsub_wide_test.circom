pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";
include "../../circuits/binsub.circom";

// Must not compile: 2^n + in[0] - in[1] can reach the prime, so the result would be taken mod p.
component main = BinSub(maxbits() - 1);
