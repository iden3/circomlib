pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";

// Num2BitsNeg(n) returns the n bits of 2**n - in, and all zeros when in is 0.
// n = 8 keeps 2**n well below the prime; n = maxbits() - 1 is the widest that the template
// allows, 2**(maxbits() - 1) being the largest power of two below the prime: 253 bits in bn128
// and 254 in bls12381.

template Main(){
    var nMax = maxbits() - 1;
    input signal in8;
    input signal inMax;

    output signal {binary} out8[8] <== Num2BitsNeg(8)(in8);
    output signal {binary} outMax[nMax] <== Num2BitsNeg(nMax)(inMax);
}

component main = Main();
