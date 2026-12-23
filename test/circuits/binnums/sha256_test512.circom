pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/sha256/sha256.circom";
include "../../../circuits/binnums/tags-managing.circom";


template Main() {
    input signal in[512]; //private
    output signal out[256];

    component sha256_2 = Sha256_bin(512);

    sha256_2.in <== BinaryCheckArray_bin(512)(in);
    out <== sha256_2.out.bits;
}

component main = Main();
