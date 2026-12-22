pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/escalarmul/escalarmul.circom";
include "../../../circuits/binnum.circom";


template Main() {
    input signal in;
    output Point {babyedwards} pout;

    var base[2] = BABYJUB_BASE8();


    component n2b = Num2Bin(253);
    component escalarMul = EscalarMul_bin(253, base);

    Point {babyedwards} aux; // Auxiliar point [0,1]
    aux.x <== 0;
    aux.y <== 1;
    escalarMul.pin <== aux;

    var i;

    in ==> n2b.in;

    n2b.out ==> escalarMul.in;


    escalarMul.pout ==> pout;
}

component main = Main();
