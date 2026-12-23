pragma circom 2.3.0;
pragma prime generic;

include "../../../circuits/binnums/sha256/constants.circom";

template A() {
    input signal in;
    component h0;
    h0 = K_bin(8);

    var lc = 0;
    var e = 1;
    for (var i=0; i<32; i++) {
        lc = lc + e*h0.out.bits[i];
        e *= 2;
    }

    lc === in;
}

component main {public [in]} = A();
