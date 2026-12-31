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

include "bitify.circom";
include "aliascheck.circom";
include "compconstant.circom";
include "babyjub.circom";
include "babyjub_params.circom";

// The templates and functions of this file work for the prime fields of bn128 and of bls12381.
// The curve is Baby Jubjub in the first one and Jubjub in the second one: see curves.circom.

/*
    sqrt(n) returns a square root r of n (r * r = n mod p), or 0 if n is not a square.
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


template Bits2Point() {
    signal input in[256];
    signal output out[2];
}

/*
    Encoding of a point in 256 bits:
        in[0..maxbits()-1]   the bits of y
        in[maxbits()..254]   0 (in[254] in bn128, none in bls12381)
        in[255]              the sign of x: 0 if x is not above (p-1)/2, 1 otherwise
    maxbits() is the number of bits of the prime: 254 in bn128 and 255 in bls12381.
    Bits2Point_Strict checks that in is made of bits.
*/
template Bits2Point_Strict() {
    signal input in[256];
    signal output out[2];

    var nb = maxbits();
    var i;

    // Check that y is given in bits. in[255] is one because it is equal to signCalc.out
    for (i=0; i<nb; i++) {
        in[i] * (in[i] - 1) === 0;
    }

    // Check aliasing
    component aliasCheckY = AliasCheck();
    for (i=0; i<nb; i++) {
        aliasCheckY.in[i] <== in[i];
    }
    for (i=nb; i<255; i++) {
        in[i] === 0;
    }

    component b2nY = Bits2Num(nb);
    for (i=0; i<nb; i++) {
        b2nY.in[i] <== in[i];
    }

    out[1] <== b2nY.out;

    var a = babyjub_a();
    var d = babyjub_d();

    var y2 = out[1] * out[1];

    var x = sqrt(   (1-y2)/(a - d*y2)  );

    if (in[255] == 1) x = -x;

    out[0] <-- x;

    component babyCheck = BabyCheck();
    babyCheck.x <== out[0];
    babyCheck.y <== out[1];

    // Num2Bits(maxbits()) checks that its output is below the prime
    component n2bX = Num2Bits(nb);
    n2bX.in <== out[0];

    component signCalc = CompConstant((-1) \ 2); // (p-1)/2
    for (i=0; i<nb; i++) {
        signCalc.in[i] <== n2bX.out[i];
    }

    signCalc.out === in[255];
}


template Point2Bits() {
    signal input in[2];
    signal output out[256];


}

// out is the encoding of Bits2Point_Strict
template Point2Bits_Strict() {
    signal input in[2];
    signal output out[256];

    var nb = maxbits();
    var i;

    // Num2Bits(maxbits()) checks that its output is below the prime
    component n2bX = Num2Bits(nb);
    n2bX.in <== in[0];
    component n2bY = Num2Bits(nb);
    n2bY.in <== in[1];

    component signCalc = CompConstant((-1) \ 2); // (p-1)/2
    for (i=0; i<nb; i++) {
        signCalc.in[i] <== n2bX.out[i];
    }

    for (i=0; i<nb; i++) {
        out[i] <== n2bY.out[i];
    }
    for (i=nb; i<255; i++) {
        out[i] <== 0;
    }
    out[255] <== signCalc.out;
}
