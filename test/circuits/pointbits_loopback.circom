pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/pointbits.circom";


template Main() {
    input signal in[2];

    var i;

    component p2b = Point2Bits_Strict();
    component b2p = Bits2Point_Strict();

    Point p;
    p.x <== in[0];
    p.y <== in[1];
    p2b.pin <== BabyCheck()(p);

    b2p.in <== p2b.out;

    b2p.pout === p2b.pin;

    // Exposed so the encoding itself can be checked, not only the fact that
    // Point2Bits_Strict and Bits2Point_Strict undo each other.
    BinaryPoint(maxbits()) output bits <== p2b.out;
}

component main = Main();
