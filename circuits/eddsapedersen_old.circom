/*
    Copyright 2018 0KIMS association.

    This file is part of circom (Zero Knowledge Circuit Compiler).

    circom is a free software: you can redistribute it and/or modify it
    under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    circom is distributed in the hope that it will be useful, but WITHOUT
    ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
    or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public
    License for more details.

    You should have received a copy of the GNU General Public License
    along with circom. If not, see <https://www.gnu.org/licenses/>.
*/

pragma circom 2.1.5;
pragma prime bn128, bls12381;

// The templates and functions of this file work for the prime fields of bn128 and of bls12381.
// The curve is Baby Jubjub in the first one and Jubjub in the second one: see curves.circom.

include "comparators.circom";
include "pointbits.circom";
include "pedersen.circom";
include "escalarmul/escalarmulany.circom";
include "escalarmul/escalarmulfix.circom";

/*

*** EdDSAPedersenVerifier(n): template that implements the EdDSA verification protocol based on Pedersen hash for a message of size n. The circuit receives the message that we want to verify, the public key and the signature, and checks that the signature is valid.
        - Inputs: msg[n] -> msg encoded in bits
                            requires tag binary
                  A -> public key, a point of the curve in Edwards representation, as a
                       BinaryPoint(maxbits()) bus: binY[0..maxbits()-1] are the bits of y and
                       signX is the sign of x
                  R8 -> the point of the signature, encoded the same way as A
                  S -> the scalar of the signature, which must be below l, the order of the
                       prime subgroup of the curve (BABYJUB_SUBORDER() of curves.circom).
                       It is carried in a BinaryPoint(maxbits()) only because that bus holds
                       the bits needed: binY[0..maxbits()-1] are the low bits and signX is
                       the next one, which the template constrains to 0. It is a scalar, not a point.
        - Outputs: None

    maxbits() is the number of bits of the prime: 254 in bn128 and 255 in bls12381.

    A and R8 are usually 256 bits on the wire: the bits of y, then zeros up to bit 254, and
    the sign in bit 255. This is how they enter the hash. In bn128 bit 254 is always 0, and a
    BinaryPoint has no such bit, so code that converts such an encoding into these buses must
    check that bit itself and reject a non-zero one, or two encodings map to the same key.
    In bls12381 y fills the bits 0..254 and there is no spare bit.
    See test/circuits/eddsapedersen_test.circom.
*/


template EdDSAPedersenVerifier(n) {
    input signal {binary} msg[n];

    var nb = maxbits(); // bits of a field element: 254 in bn128, 255 in bls12381

    input BinaryPoint(nb) A;
    input BinaryPoint(nb) R8;
    input BinaryPoint(nb) S;
    
    Point pA;
    Point pR8;
    
    signal {binary} aux_0 <== 0;

    var i;

// Ensure S<Subgroup Order

    component  compConstant = CompConstant(nb, BABYJUB_SUBORDER() - 1);

    S.binY ==> compConstant.in;
    compConstant.out === 0;
    S.signX === 0;

// Convert A to Field elements (And verify A)
    pA <== Bits2Point_Strict()(A);


// Convert R8 to Field elements (And verify R8)
    pR8 <== Bits2Point_Strict()(R8);

// Calculate the h = H(R,A, msg)

    component hash = Pedersen(512+n);

    // Each point is hashed as 256 bits: y, zeros up to bit 254 and the sign in bit 255
    for (i=0; i<nb; i++) {
        hash.in[i] <== R8.binY[i];
    }
    for (i=nb; i<255; i++) {
        hash.in[i] <== aux_0;
    }
    hash.in[255] <== R8.signX;
    
    for (i=0; i<nb; i++) {
        hash.in[256 + i] <== A.binY[i];
    }
    for (i=nb; i<255; i++) {
        hash.in[256 + i] <== aux_0;
    }
    hash.in[256 + 255] <== A.signX;
    
    for (i=0; i<n; i++) {
        hash.in[512+i] <== msg[i];
    }

    component point2bitsH = Point2Bits_Strict();
    point2bitsH.pin <== hash.pout;

// Calculate second part of the right side:  right2 = h*8*A

    // Multiply by 8 and check that the result is not zero. This ensures that
    // the result has order l.
    Point {base, babyedwards} pA_aux;
    pA_aux.base = 1;
    pA_aux <== pA;
    Point {insubgroupl, babyedwards} A8 <== CheckandAddSubgroupLOnly()(pA_aux);

    // h is the 256 bit encoding of the hash point, read as a number
    component mulAny = EscalarMulAny(256);
    for (i=0; i<nb; i++) {
        mulAny.e[i] <== point2bitsH.out.binY[i];
    }
    for (i=nb; i<255; i++) {
        mulAny.e[i] <== aux_0; 
    }
    mulAny.e[255] <== point2bitsH.out.signX;
    
    mulAny.pin <== A8;

// Compute the right side: right =  R8 + right2

    component addRight = BabyAdd();
    addRight.pin1 <== pR8;
    addRight.pin2 <== mulAny.pout;

// Calculate left side of equation left = S*B8

    var BASE8[2] = BABYJUB_BASE8();
    component mulFix = EscalarMulFix(256, BASE8);
    for (i=0; i<nb; i++) {
        mulFix.e[i] <== S.binY[i];
    }
    for (i=nb; i<255; i++) {
        mulFix.e[i] <== aux_0;
    }
    mulFix.e[255] <== S.signX;

// Do the comparation left == right

    mulFix.pout === addRight.pout;
}

