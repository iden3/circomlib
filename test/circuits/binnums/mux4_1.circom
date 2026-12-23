pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/mux4.circom";
include "../../../circuits/binnum.circom";


template Constants() {
    var i;
    output signal out[16];

    out[0] <== 123;
    out[1] <== 456;
    out[2] <== 789;
    out[3] <== 012;
    out[4] <== 111;
    out[5] <== 222;
    out[6] <== 333;
    out[7] <== 4546;
    out[8] <== 134523;
    out[9] <== 44356;
    out[10] <== 15623;
    out[11] <== 4566;
    out[12] <== 1223;
    out[13] <== 4546;
    out[14] <== 4256;
    out[15] <== 4456;

/*
    for (i=0;i<16; i++) {
        out[i] <== i*2+100;
    }
*/

}

template Main() {
    input signal selector;//private
    output signal out;

    component mux = Mux4_bin();
    component n2b = Num2Bin(4);
    component cst = Constants();

    n2b.in <== selector;
    mux.s <== n2b.out;
    mux.c <== cst.out;

    out <== mux.out;
}

component main = Main();
