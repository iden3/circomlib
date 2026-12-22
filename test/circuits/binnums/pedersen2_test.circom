pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/pedersen.circom";
include "../../../circuits/binnum.circom";


template Main() {
    input signal in;
    output Point {babyedwards} pout;

    component pedersen = Pedersen_bin(256);

    component n2b;
    n2b = Num2Bin(253);

    var i;

    in ==> n2b.in;

    for  (i=0; i<253; i++) {
        pedersen.in.bits[i] <== n2b.out.bits[i];
    }
    signal {binary} aux_0 <== 0;
    for (i=253; i<256; i++) {
        pedersen.in.bits[i] <== aux_0;
    }

    pedersen.pout ==> pout;
}

component main = Main();


