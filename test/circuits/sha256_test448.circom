pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/sha256/sha256.circom";
include "../../circuits/tags-managing.circom";


template Main() {
    input signal in[448]; //private
    output signal out[256];

    component sha256_2 = Sha256(448);

    sha256_2.in <== BinaryCheckArray(448)(in);
    out <== sha256_2.out;
}

component main = Main();
