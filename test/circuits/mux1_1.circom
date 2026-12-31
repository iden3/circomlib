pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/mux1.circom";
include "../../circuits/bitify.circom";


template Constants() {
    var i;
    output signal out[2];

    out[0] <== 37;
    out[1] <== 47;
}

template Main() {
    input signal selector;//private
    output signal out;

    component mux = Mux1();
    component n2b = Num2Bits(1);
    component cst = Constants();

    n2b.in <== selector;
    mux.s <== n2b.out[0];
    mux.c <== cst.out;

    out <== mux.out;
}

component main = Main();
