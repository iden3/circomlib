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
include "poseidon.circom";
include "bitify.circom";
include "escalarmul/escalarmulany.circom";
include "escalarmul/escalarmulfix.circom";
include "buses.circom";
include "curves.circom";

/*

*** EdDSAPoseidonVerifier(): template that implements the EdDSA verification protocol based on poseidon hash. The circuit receives the message that we want to verify and the public and private keys (that are points of a curve in Edwards representation) and checks if the message is correct.
        - Inputs: msg -> field value
                  enabled -> bit indicating if the verification is enabled or not
                             requires tag binary
                  Ax -> x coodinate of the curve point A that is in Edwards representation
                  Ay -> y coodinate of the curve point A that is in Edwards representation
                  S -> the scalar of the signature, which must be below l, the order of the prime subgroup
                       of the curve (BABYJUB_SUBORDER() of curves.circom): 251 bits in Baby Jubjub, 252 in Jubjub
                  R8x -> x coodinate of the curve point R8 that is in Edwards representation
                  R8y -> y coodinate of the curve point R8 that is in Edwards representation
        - Outputs: None
*/


template EdDSAPoseidonVerifier() {
    input signal {binary} enabled;
    input Point {babyedwards} A;

    input signal S;
    input Point {babyedwards} R8;

    input signal M;

    var i;

// Ensure S<Subgroup Order

    component snum2bits = Num2Bits(253);
    snum2bits.in <== S;

    var nb = maxbits(); // bits of a field element: 254 in bn128, 255 in bls12381

    component  compConstant = CompConstant(nb, BABYJUB_SUBORDER() - 1);

    for (i=0; i<253; i++) {
        snum2bits.out[i] ==> compConstant.in[i];
    }
    
    signal {binary} aux_0 <== 0;
    for (i=253; i<nb; i++) {
        compConstant.in[i] <== aux_0;
    }
    compConstant.out*enabled === 0;

// Calculate the h = H(R,A, msg)

    component hash = Poseidon(5);

    hash.inputs[0] <== R8.x;
    hash.inputs[1] <== R8.y;
    hash.inputs[2] <== A.x;
    hash.inputs[3] <== A.y;
    hash.inputs[4] <== M;

    // h is a field element: Num2Bits(maxbits()) also checks that the bits are below the prime
    component h2bits = Num2Bits(nb);
    h2bits.in <== hash.out;

// Calculate second part of the right side:  right2 = h*8*A

    // Multiply by 8. This also ensures that the result is in the subgroup
    // (of order l, or the identity).
    Point {base, babyedwards} A_aux;
    A_aux.base = 1;
    A_aux <== A;
    Point {insubgrouplorunit, babyedwards} A8 <== CheckandAddSubgroupLOrUnit()(A_aux);

    // We check that 8*A is not zero if enabled.
    component isZero = IsZero();
    isZero.in <== A8.x;
    isZero.out*enabled === 0;

    component mulAny = EscalarMulAnyOrUnit(nb);
    mulAny.e <== h2bits.out;
    mulAny.pin <== A8;


// Compute the right side: right =  R8 + right2

    component addRight = BabyAdd();
    addRight.pin1 <== R8;
    addRight.pin2 <== mulAny.pout;

// Calculate left side of equation left = S*B8

    var BASE8[2] = BABYJUB_BASE8();
    component mulFix = EscalarMulFix(253, BASE8);
    mulFix.e <== snum2bits.out;

// Do the comparation left == right if enabled;

    component eqCheckX = ForceEqualIfEnabled();
    eqCheckX.enabled <== enabled;
    eqCheckX.in[0] <== mulFix.pout.x;
    eqCheckX.in[1] <== addRight.pout.x;

    component eqCheckY = ForceEqualIfEnabled();
    eqCheckY.enabled <== enabled;
    eqCheckY.in[0] <== mulFix.pout.y;
    eqCheckY.in[1] <== addRight.pout.y;
}
