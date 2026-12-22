pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/sha256/sha256_2.circom";

template Main() {
    input signal a; //private
    input signal b; //private
    output signal out;

    component sha256_2 = Sha256_2();

    sha256_2.a <== a;
    sha256_2.b <== b;
    out <== sha256_2.out;
}

component main = Main();
