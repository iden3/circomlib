pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/escalarmul/escalarmul.circom";
include "../../../circuits/binnums/tags-managing.circom";

template Main() {
    input signal in[256];
    output Point {babyedwards} pout;
    
    BinaryNumber(256) aux_in <== BinaryCheckArray_bin(256)(in);
    var i;

    var base[2] = BABYJUB_BASE8();

    component escalarMul = EscalarMul_bin(256, base);
    Point {babyedwards} paux;
    paux.x <== 0;
    paux.y <== 1;
	
    paux ==> escalarMul.pin; 
    aux_in ==> escalarMul.in;

    escalarMul.pout ==> pout;
}

component main = Main();
