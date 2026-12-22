pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/escalarmul/escalarmulany.circom";
include "../../../circuits/binnum.circom";

template Main() {
    input signal e;
    input Point p;
    output Point {babyedwards} pout;
    
    // p is assumed to be in the subgroup of order l or the identity (the test uses BASE8)
    Point {insubgrouplorunit, babyedwards} checked_p <== BabyCheck()(p);

    component n2b = Num2Bin(253);
    component escalarMulAny = EscalarMulAnyOrUnit_bin(253);

    escalarMulAny.pin <== checked_p;

    e ==> n2b.in;
    n2b.out ==> escalarMulAny.e;

    escalarMulAny.pout ==> pout;

}

component main = Main();

