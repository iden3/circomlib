pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnum.circom";
include "../../../circuits/binnums/binsub.circom";
include "../../../circuits/buses.circom";

template A() {
    input signal a; //private
    input signal b;
    output signal out;

    var i;

    component n2ba = Num2Bin(16);
    component n2bb = Num2Bin(16);
    component sub = BinSub_bin(16);
    component b2n = Bits2Num(16);

    n2ba.in <== a;
    n2bb.in <== b;

    sub.in[0] <== n2ba.out;
    sub.in[1] <== n2bb.out;
    
    b2n.in <== sub.out.bits;

    out <== b2n.out;
}

component main = A();
