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
pragma circom 2.3.0;
pragma prime bn128, bls12381;

// The templates and functions of this file work for the prime fields of bn128 and of bls12381.
// The curve is Baby Jubjub in the first one and Jubjub in the second one: see curves.circom.

include "bitify.circom";
include "aliascheck.circom";
include "comparators.circom";
include "babyjub.circom";
include "buses.circom";
include "curves.circom";

/*

*** sqrt(n): function that returns the square root of the value n. 
    That is, it returns a value r s.t. r * r = n mod p, or 0 if n is not a square.
    Of the two roots it returns the one that is not above (p-1)/2.

    It is the Tonelli-Shanks algorithm. Its parameters are computed from the field, so the
    function works for any odd prime p:
        p - 1 = Q * 2^m with Q odd
        c = z^Q, with z the smallest value that is not a square
    
 */

function sqrt(n) {

    if (n == 0) {
        return 0;
    }

    // Test that have solution
    var res = n ** ((-1) >> 1);
//        if (res!=1) assert(false, "SQRT does not exists");
    if (res!=1) return 0;

    // p - 1 = Q * 2^m, with Q odd
    var m = 0;
    var Q = -1;
    while ((Q & 1) == 0) {
        Q = Q >> 1;
        m++;
    }

    // z is not a square, so c = z^Q has order 2^m
    var z = 2;
    while (z ** ((-1) >> 1) == 1) {
        z++;
    }
    var c = z ** Q;

    var t = n ** Q;
    var r = n ** ((Q+1)>>1);
    var sq;
    var i;
    var b;
    var j;

    while ((r != 0)&&(t != 1)) {
        sq = t*t;
        i = 1;
        while (sq!=1) {
            i++;
            sq = sq*sq;
        }

        // b = c ^ m-i-1
        b = c;
        for (j=0; j< m-i-1; j ++) b = b*b;

        m = i;
        c = b*b;
        t = t*c;
        r = r*b;
    }

    if (r < 0 ) {
        r = -r;
    }

    return r;
}

/*

*** Bits2Point_Strict(): template that receives the encoding of a point of a curve and returns its Edwards representation
        - Inputs: in -> BinaryPoint(maxbits()) bus encoding the point in maxbits() + 1 bits
                        requires tag binary on both fields
        - Outputs: pout -> curve point using Edwards representation
                           satisfies tag babyedwards
                               
    Encoding:
       in.binY[0..maxbits()-1] -> binary representation of pout.y
       in.signX -> if pout.x is positive (not above (p-1)/2) then 0, else 1

    maxbits() is the number of bits of the prime: 254 in bn128 and 255 in bls12381.

    The encoding of a point on the wire is usually 256 bits: the bits of y, then zeros up to
    bit 254, and the sign in bit 255. In bn128 this leaves bit 254 always 0. A BinaryPoint
    has no such bit, so code that converts such an encoding into the bus must check that
    bit itself and reject a non-zero one. Two encodings otherwise map to the same point.
    In bls12381 y fills the bits 0..254 and there is no spare bit.
    See test/circuits/eddsapedersen_test.circom.
*/


template Bits2Point_Strict() {
    var nb = maxbits();
    BinaryPoint(nb) input in;
    output Point {babyedwards} pout;

    var i;

    // Check aliasing
    component aliasCheckY = AliasCheck();
    aliasCheckY.in <== in.binY;

    component b2nY = Bits2Num(nb);
    b2nY.in <== in.binY;

    pout.y <== b2nY.out;

    var a = BABYJUB_A();
    var d = BABYJUB_D();

    var y2 = pout.y * pout.y;

    var x = sqrt(   (1-y2)/(a - d*y2)  );

    if (in.signX == 1) x = -x;

    pout.x <-- x;

    component babyCheck = BabyCheck();
    babyCheck.pin <== pout;

    component n2bX = Num2Bits(nb);
    n2bX.in <== pout.x;
    component aliasCheckX = AliasCheck();
    aliasCheckX.in <== n2bX.out;

    component signCalc = CompConstant(maxbits(), (-1) \ 2); // (p-1)/2
    signCalc.in <== n2bX.out;

    signCalc.out === in.signX;
}


/*

*** Point2Bits_Strict(): template that receives a point of the curve as an input and returns its encoding
        - Inputs: pin -> curve point using Edwards representation
                         requires tag babyedwards
        - Outputs: out -> BinaryPoint(maxbits()) bus encoding the point in maxbits() + 1 bits
                          both fields satisfy tag binary
                               
    Encoding:
       out.binY[0..maxbits()-1] -> binary representation of pin.y
       out.signX -> if pin.x is positive (not above (p-1)/2) then 0, else 1

    To widen this to the usual 256 bit encoding, the bits from maxbits() to 254 are 0
    (only bit 254 in bn128, none in bls12381) and bit 255 is out.signX.
*/

template Point2Bits_Strict() {
    input Point {babyedwards} pin;
    var nb = maxbits();
    BinaryPoint(nb) output out;

    var i;

    component n2bX = Num2Bits(nb);
    n2bX.in <== pin.x;
    component n2bY = Num2Bits(nb);
    n2bY.in <== pin.y;

    component aliasCheckX = AliasCheck();
    component aliasCheckY = AliasCheck();
    aliasCheckX.in <== n2bX.out;
    aliasCheckY.in <== n2bY.out;

    component signCalc = CompConstant(maxbits(), (-1) \ 2); // (p-1)/2
    signCalc.in <== n2bX.out;

    out.binY <== n2bY.out;
    out.signX <== signCalc.out;
}
