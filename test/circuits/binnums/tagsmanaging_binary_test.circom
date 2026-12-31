pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/tags-managing.circom";

// BinaryCheck and BinaryCheckArray: constrain the inputs to be binary and
// hand back the same values carrying the binary tag.

template A(n){
    input signal in;
    input signal ina[n];

    output signal {binary} out <== BinaryCheck()(in);
    BinaryNumber(n) outb <== BinaryCheckArray_bin(n)(ina);
    output signal {binary} outa[n] <== outb.bits;
}

component main = A(3);
