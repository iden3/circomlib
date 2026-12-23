pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/pedersen_old.circom";
include "../../circuits/bitify.circom";


template Main() {
    input signal in[2];
    output Point {babyedwards} pout;

    component pedersen = Pedersen(250*2);

    component n2b[2];
    n2b[0] = Num2Bits(250);
    n2b[1] = Num2Bits(250);

    var i;

    n2b[0].in <== in[0];
    n2b[1].in <== in[1];

    for  (i=0; i<250; i++) {
        pedersen.in[i] <== n2b[0].out[i];
        pedersen.in[250+i] <== n2b[1].out[i];
    }

    pout <== pedersen.pout;
}

component main = Main();
