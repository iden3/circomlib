pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/escalarmulw4table.circom";


template Main() {
    signal input in;
    signal output out[16][2];
    var base[2] = BABYJUB_BASE8();

    var escalarMul[16][2] = EscalarMulW4Table(base, 0);
    for (var i=0; i<16; i++) {
        out[i][0] <== escalarMul[i][0]*in;
        out[i][1] <== escalarMul[i][1]*in;
    }
}

component main = Main();
