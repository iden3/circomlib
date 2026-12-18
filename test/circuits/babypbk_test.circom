pragma circom 2.0.0;
include "../../circuits/babyjub.circom";
include "../../circuits/tags-managing.circom";

template BabyPbk_aux() {
    input signal in;
    output Point {babyedwards} pout;

    var r = BABYJUB_SUBORDER();
    signal in_aux <== MinMaxValueCheck(1,r-1)(in);
    pout <== BabyPbk()(in_aux);
}

component main = BabyPbk_aux();
