pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/pedersen_old.circom";
include "../../../circuits/binnum.circom";


template Main() {
    input signal in[2];
    output Point {babyedwards} pout;

    component pedersen = Pedersen_bin(250*2);

    component n2b[2];
    n2b[0] = Num2Bin(250);
    n2b[1] = Num2Bin(250);

    var i;

    in[0] ==> n2b[0].in;
    in[1] ==> n2b[1].in;

    for  (i=0; i<250; i++) {
        n2b[0].out.bits[i] ==> pedersen.in.bits[i];
        n2b[1].out.bits[i] ==> pedersen.in.bits[250+i];
    }

    pedersen.pout ==> pout;
}

component main = Main();
