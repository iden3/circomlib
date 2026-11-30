pragma circom 2.1.5;

include "../../circuits/binnum.circom";
include "../../circuits/binnumsub.circom";
include "../../circuits/buses.circom";

template A(n) {
    input signal in[2];
    BinaryNumber(n) output out;

    BinaryNumber(n) bits[2];
    bits[0] <== Num2Bin(n)(in[0]);
    bits[1] <== Num2Bin(n)(in[1]);

    out <== BinNumSub(n)(bits);
}

component main = A(254);
