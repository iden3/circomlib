pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/mux2.circom";
include "../../circuits/bitify.circom";


template Constants() {
    var i;
    signal output out[4];

    out[0] <== 37;
    out[1] <== 47;
    out[2] <== 53;
    out[3] <== 71;
}

template Main() {
    var i;
    signal input selector;//private
    signal output out;

    component mux = Mux2();
    component n2b = Num2Bits(2);
    component cst = Constants();

    n2b.in <== selector;
    for (i=0; i<2; i++) {
        mux.s[i] <== n2b.out[i];
    }
    for (i=0; i<4; i++) {
        mux.c[i] <== cst.out[i];
    }

    out <== mux.out;
}

component main = Main();
