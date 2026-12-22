pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmulfix.circom";
include "../../circuits/bitify.circom";


template Main() {
    signal input e;
    signal output out[2];

    var base[2] = BABYJUB_BASE8();


    component n2b = Num2Bits(253);
    component escalarMul = EscalarMulFix(253, base);

    var i;

    e ==> n2b.in;

    for  (i=0; i<253; i++) {
        n2b.out[i] ==> escalarMul.e[i];
    }

    escalarMul.out[0] ==> out[0];
    escalarMul.out[1] ==> out[1];
}

component main = Main();

