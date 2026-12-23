pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/pedersen.circom";
include "../../circuits/bitify.circom";


template Main() {
    input signal in;
    output Point {babyedwards} pout;

    component pedersen = Pedersen(256);

    component n2b;
    n2b = Num2Bits(253);

    var i;

    n2b.in <== in;

    for  (i=0; i<253; i++) {
        pedersen.in[i] <== n2b.out[i];
    }
    signal {binary} aux_0 <== 0;
    for (i=253; i<256; i++) {
        pedersen.in[i] <== aux_0;
    }

    pout <== pedersen.pout;
}

component main = Main();


