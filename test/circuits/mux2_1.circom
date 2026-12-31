pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/mux2.circom";
include "../../circuits/bitify.circom";


template Constants() {
    var i;
    output signal out[4];

    out[0] <== 37;
    out[1] <== 47;
    out[2] <== 53;
    out[3] <== 71;
}

template Main() {
    input signal selector;//private
    output signal out;

    component mux = Mux2();
    component n2b = Num2Bits(2);
    component cst = Constants();

    n2b.in <== selector;
    mux.s <== n2b.out;
    mux.c <== cst.out;

    out <== mux.out;
}

component main = Main();
