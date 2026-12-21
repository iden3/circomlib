pragma circom 2.1.5;

include "../../circuits/binnum.circom";
include "../../circuits/binnumsub.circom";
include "../../circuits/buses.circom";

// The widest BinNumSub: n = maxbits() - 2.
template A(n) {
    input signal in[2];
    output signal out;

    BinaryNumber(n) bits[2];
    bits[0] <== Num2Bin(n)(in[0]);
    bits[1] <== Num2Bin(n)(in[1]);
    BinaryNumber(n) diff <== BinNumSub(n)(bits);
    out <== Bits2Num(n)(diff.bits);
}

component main = A(252);
