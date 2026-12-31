pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/comparators.circom";
include "../../circuits/tags-managing.circom";

template A(){
    var n = maxbits(); // bits of the prime: 254 in bn128, 255 in bls12381
    input signal in[n];
    component csign = Sign();
    csign.in <== BinaryCheckArray(n)(in);
    output signal {binary} sign <== csign.sign;

}

component main = A();
