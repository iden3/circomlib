pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/montgomery.circom";
include "../../circuits/babyjub.circom";

template Main(){
    input Point a;
    output Point out;
    // a is assumed to be in the subgroup of order l (the test uses BASE8)
    Point {insubgroupl, babyedwards} checked_a <== BabyCheck()(a);
    out <== Edwards2Montgomery(0)(checked_a);
}


component main = Main();

