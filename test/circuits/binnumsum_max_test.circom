pragma circom 2.1.5;

include "../../circuits/binnum.circom";
include "../../circuits/binnumsum.circom";
include "../../circuits/buses.circom";

// The largest sum, 3 * (2^252 - 1), is just below p in bn128: out takes maxbits() = 254 bits
// and goes through the alias check.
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

component main = A(252, 3);
