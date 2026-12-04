pragma circom 2.1.5;

include "../../../circuits/binnums/comparators.circom";
include "../../../circuits/binnum.circom";

// Sign_bin requires the bus tag unique, so its input comes from Num2Bin(254):
// the bits are the canonical representation of in, below the prime.

template A(){
    input signal in;
    output signal {binary} sign <== Sign_bin()(Num2Bin(254)(in));
}

component main = A();
