pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/pointbits.circom";


template Main() {
    signal input in[2];

    var i;

    component p2b = Point2Bits_Strict();
    component b2p = Bits2Point_Strict();

    p2b.in[0] <== in[0];
    p2b.in[1] <== in[1];

    for (i=0; i<256; i++) {
        b2p.in[i] <== p2b.out[i];
    }

    b2p.out[0] === in[0];
    b2p.out[1] === in[1];

    // Exposed so the encoding itself can be checked, not only the fact that
    // Point2Bits_Strict and Bits2Point_Strict undo each other.
    signal output bits[256];
    for (i=0; i<256; i++) {
        bits[i] <== p2b.out[i];
    }
}

component main = Main();
