pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/mux3.circom";
include "../../circuits/bitify.circom";


template Constants() {
    var i;
    signal output out[8];

    out[0] <== 37;
    out[1] <== 47;
    out[2] <== 53;
    out[3] <== 71;
    out[4] <== 89;
    out[5] <== 107;
    out[6] <== 163;
    out[7] <== 191;
}

template Main() {
    var i;
    signal input selector;//private
    signal output out;

    component mux = Mux3();
    component n2b = Num2Bits(3);
    component cst = Constants();

    n2b.in <== selector;
    for (i=0; i<3; i++) {
        mux.s[i] <== n2b.out[i];
    }
    for (i=0; i<8; i++) {
        mux.c[i] <== cst.out[i];
    }

    out <== mux.out;
}

component main = Main();
