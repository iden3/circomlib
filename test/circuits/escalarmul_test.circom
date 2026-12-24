pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul.circom";
include "../../circuits/bitify.circom";


template Main() {
    signal input in;
    signal output out[2];

    var base[2] = BABYJUB_BASE8();


    component n2b = Num2Bits(253);
    component escalarMul = EscalarMul(253, base);

    escalarMul.inp[0] <== 0;
    escalarMul.inp[1] <== 1;

    var i;

    n2b.in <== in;

    for  (i=0; i<253; i++) {
        escalarMul.in[i] <== n2b.out[i];
    }

    out[0] <== escalarMul.out[0];
    out[1] <== escalarMul.out[1];
}

component main = Main();
