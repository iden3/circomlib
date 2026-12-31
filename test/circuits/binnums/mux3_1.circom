pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/mux3.circom";
include "../../../circuits/binnum.circom";


template Constants() {
    var i;
    output signal out[8];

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
    input signal selector;//private
    output signal out;

    component mux = Mux3_bin();
    component n2b = Num2Bin(3);
    component cst = Constants();

    n2b.in <== selector;
    mux.s <== n2b.out;
    mux.c <== cst.out;

    out <== mux.out;
}

component main = Main();
