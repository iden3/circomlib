pragma circom 2.1.5;

include "../../circuits/binsum.circom";
include "../../circuits/tags-managing.circom";

// Must not compile in bn128: 7 * (2^251 - 1) is above p, so the sum would be taken mod p.
template A(n, ops) {
    input signal in[ops][n];
    output signal out[nbits((2**n - 1) * ops)];

    signal {binary} bits[ops][n];
    for (var j = 0; j < ops; j++) {
        bits[j] <== BinaryCheckArray(n)(in[j]);
    }
    out <== BinSum(n, ops)(bits);
}

component main = A(251, 7);
