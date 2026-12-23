pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/comparators.circom";
include "../../../circuits/binnum.circom";

// Sign_bin requires the bus tag unique, so its input comes from Num2Bin(maxbits()):
// the bits are the canonical representation of in, below the prime.

template A(){
    input signal in;
    output signal {binary} sign <== Sign_bin()(Num2Bin(maxbits())(in));
}

component main = A();
