pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnum.circom";
include "../../../circuits/binnums/binsum.circom";

template A() {
    input signal a; //private
    input signal b;
    output signal out;

    var i;

    component n2ba = Num2Bin(32);
    component n2bb = Num2Bin(32);
    component sum = BinSum_bin(32,2);
    component b2n = Bits2Num(33); 

    n2ba.in <== a;
    n2bb.in <== b;

    sum.in[0] <== n2ba.out;
    sum.in[1] <== n2bb.out;

    b2n.in <== sum.out.bits;

    out <== b2n.out;
}

component main = A();
