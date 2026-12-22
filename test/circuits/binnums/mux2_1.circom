pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/mux2.circom";
include "../../../circuits/binnum.circom";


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

    component mux = Mux2_bin();
    component n2b = Num2Bin(2);
    component cst = Constants();

    selector ==> n2b.in;
    n2b.out ==> mux.s;
    cst.out ==> mux.c;

    mux.out ==> out;
}

component main = Main();
