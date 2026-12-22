pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";

// Num2BitsNeg(n) returns the n bits of 2**n - in, and all zeros when in is 0.
// n = 8 keeps 2**n well below the prime; n = maxbits() (254 in bn128, 255 in
// bls12381) is the width at which 2**n wraps, which is where the in = 0 case
// used to have no solution.

template Main(){
    var nFull = maxbits();
    input signal in8;
    input signal inFull;

    output signal {binary} out8[8] <== Num2BitsNeg(8)(in8);
    output signal {binary} outFull[nFull] <== Num2BitsNeg(nFull)(inFull);
}

component main = Main();
