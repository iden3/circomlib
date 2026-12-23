pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul/escalarmulfix.circom";
include "../../circuits/bitify.circom";

// EscalarMulFix with n = 249, one of the sizes (247..249) that used to fail to compile.
template Main() {
    input signal e;
    output Point {babyedwards} pout;

    var base[2] = BABYJUB_BASE8();

    component n2b = Num2Bits(249);
    component escalarMul = EscalarMulFix(249, base);

    n2b.in <== e;
    escalarMul.e <== n2b.out;

    pout <== escalarMul.pout;
}

component main = Main();
