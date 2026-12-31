pragma circom 2.3.0;
pragma prime bn128, bls12381;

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

component main = A(maxbits() - 2);
