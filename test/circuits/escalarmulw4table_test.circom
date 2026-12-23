pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmul/escalarmulw4table.circom";


template Main() {
    input signal in;
    output signal out[16][2];
    var base[2] = BABYJUB_BASE8();

    var escalarMul[16][2] = EscalarMulW4Table(base, 0);
    for (var i=0; i<16; i++) {
        out[i][0] <== escalarMul[i][0]*in;
        out[i][1] <== escalarMul[i][1]*in;
    }
}

component main = Main();
