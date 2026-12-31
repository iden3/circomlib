pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul/escalarmul.circom";
include "../../circuits/tags-managing.circom";

template Main() {
    input signal in[256];
    output Point {babyedwards} pout;
    
    signal {binary} aux_in[256] <== BinaryCheckArray(256)(in);
    var i;

    var base[2] = BABYJUB_BASE8();

    component escalarMul = EscalarMul(256, base);
    Point {babyedwards} paux;
    paux.x <== 0;
    paux.y <== 1;
	
    escalarMul.pin <== paux; 
    escalarMul.in <== aux_in;

    pout <== escalarMul.pout;
}

component main = Main();
