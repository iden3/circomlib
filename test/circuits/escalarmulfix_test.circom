pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul/escalarmulfix.circom";
include "../../circuits/bitify.circom";


template Main() {
    input signal e;
    output Point {babyedwards} pout;

    var base[2] = BABYJUB_BASE8();


    component n2b = Num2Bits(253);
    component escalarMul = EscalarMulFix(253, base);

    var i;

    e ==> n2b.in;

    n2b.out ==> escalarMul.e;

    escalarMul.pout ==> pout;
}

component main = Main();

