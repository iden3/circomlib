pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/escalarmul/escalarmulfix.circom";
include "../../../circuits/binnum.circom";


template Main() {
    input signal e;
    output Point {babyedwards} pout;

    var base[2] = BABYJUB_BASE8();


    component n2b = Num2Bin(253);
    component escalarMul = EscalarMulFix_bin(253, base);

    var i;

    e ==> n2b.in;

    n2b.out ==> escalarMul.e;

    escalarMul.pout ==> pout;
}

component main = Main();

