pragma circom 2.1.5;

include "../../circuits/binnum.circom";
include "../../circuits/binnumsum.circom";
include "../../circuits/buses.circom";

// Must not compile in bn128: 7 * (2^251 - 1) is above p, so the sum would be taken mod p.
template A(n, ops) {
    input signal in[ops];
    output signal out;

    BinaryNumber(n) bits[ops];
    for (var j = 0; j < ops; j++) {
        bits[j] <== Num2Bin(n)(in[j]);
    }
    BinaryNumber(nbits((2**n - 1) * ops)) sum <== BinNumSum(n, ops)(bits);
    out <== Bits2Num(nbits((2**n - 1) * ops))(sum.bits);
}

component main = A(251, 7);
