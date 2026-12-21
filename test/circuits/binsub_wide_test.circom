pragma circom 2.1.5;

include "../../circuits/binsub.circom";
include "../../circuits/tags-managing.circom";

// Must not compile in bn128: 2^253 + in[0] - in[1] can reach p, so the result would be taken mod p.
template A(n) {
    input signal in[2][n];
    output signal out[n];

    signal {binary} bits[2][n];
    bits[0] <== BinaryCheckArray(n)(in[0]);
    bits[1] <== BinaryCheckArray(n)(in[1]);
    out <== BinSub(n)(bits);
}

component main = A(253);
