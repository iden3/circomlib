pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";

// Must not compile: 2^maxbits() is above the prime, so the template would negate against
// 2^maxbits() mod p.
component main = Num2BitsNeg(maxbits());
