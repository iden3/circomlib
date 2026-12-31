pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/mux1.circom";
include "../../circuits/bitify.circom";


template Constants() {
    var i;
    signal output out[2];

    out[0] <== 37;
    out[1] <== 47;
}

template Main() {
    var i;
    signal input selector;//private
    signal output out;

    component mux = Mux1();
    component n2b = Num2Bits(1);
    component cst = Constants();

    n2b.in <== selector;
    mux.s <== n2b.out[0];
    for (i=0; i<2; i++) {
        mux.c[i] <== cst.out[i];
    }

    out <== mux.out;
}

component main = Main();
