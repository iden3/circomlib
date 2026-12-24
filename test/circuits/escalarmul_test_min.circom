pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul.circom";


template Main() {
    signal input in[256];
    signal output out[2];

    var i;

    var base[2] = BABYJUB_BASE8();

    component escalarMul = EscalarMul(256, base);

    escalarMul.inp[0] <== 0;
    escalarMul.inp[1] <== 1;

    for  (i=0; i<256; i++) {
        escalarMul.in[i] <== in[i];
    }

    out[0] <== escalarMul.out[0];
    out[1] <== escalarMul.out[1];
}

component main = Main();
