pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";

// Num2BitsNeg(n) returns the n bits of 2**n - in, and all zeros when in is 0.
// n = 8 keeps 2**n well below the prime; n = maxbits() is the width at which 2**n
// wraps, which is where the in = 0 case used to have no solution.

template Main(){
    signal input in8;
    signal input inMax;

    signal output out8[8] <== Num2BitsNeg(8)(in8);
    signal output outMax[maxbits()] <== Num2BitsNeg(maxbits())(inMax);
}

component main = Main();
