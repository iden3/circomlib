pragma circom 2.1.5;

include "../../circuits/binsum.circom";
include "../../circuits/tags-managing.circom";

// The largest sum, 3 * (2^252 - 1), is just below p in bn128: out takes maxbits() = 254 bits
// and goes through the alias check.
template A(n, ops) {
    input signal in[ops][n];
    output signal out[nbits((2**n - 1) * ops)];

    signal {binary} bits[ops][n];
    for (var j = 0; j < ops; j++) {
        bits[j] <== BinaryCheckArray(n)(in[j]);
    }
    out <== BinSum(n, ops)(bits);
}

component main = A(252, 3);
