pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul/escalarmulany.circom";
include "../../circuits/bitify.circom";

// EscalarMulAny with a one-bit (last) segment: n = 149 = 1 (mod 148).
template Main() {
    input signal e;
    input Point p;
    output Point {babyedwards} pout;

    // p is assumed to be in the subgroup of order l or the identity (the test uses BASE8)
    Point {insubgrouplorunit, babyedwards} checked_p <== BabyCheck()(p);

    component n2b = Num2Bits(149);
    component escalarMulAny = EscalarMulAnyOrUnit(149);

    escalarMulAny.pin <== checked_p;

    n2b.in <== e;
    escalarMulAny.e <== n2b.out;

    pout <== escalarMulAny.pout;
}

component main = Main();
