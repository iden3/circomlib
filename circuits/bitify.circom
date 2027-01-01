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
pragma prime generic;

include "comparators.circom";
include "aliascheck.circom";

/*
*** maxbits(): function that returns the number of bits that we use to represent the prime generating the field
        - Inputs: None
        - Outputs: number of bits that we use to represent the field

    Example: if we consider the prime p = 11, then maxbits() = 4.
    It is 254 for bn128 and 255 for bls12381.
*/

function maxbits(){
    var n = 1;
    var r = 1;
    while(2 * n > n){
        n = n * 2;
        r = r + 1;
    }
    return r + 1;
}

/*
*** nbits(a): function that returns the number of bits that we need to represent the value a
        - Inputs: a -> field value
        - Outputs: number of bits needed to represent a

    Example: nbits(7) = 3, nbits(10) = 4
*/

function nbits(a) {
   var r = 0;
   while (a != 0){
      a = a >> 1;
      r = r + 1;
   }
   return r;
}


// If n == maxbits() then 2^n > p, so some values have two n-bit representations (x and x + p).
// In that case out is alias-checked, so that it is the representation below the prime.
template Num2Bits(n) {
    signal input in;
    signal output out[n];
    var lc1=0;

    assert(n <= maxbits());

    var e2=1;
    for (var i = 0; i<n; i++) {
        out[i] <-- (in >> i) & 1;
        out[i] * (out[i] -1 ) === 0;
        lc1 += out[i] * e2;
        e2 = e2+e2;
    }

    lc1 === in;

    if (n == maxbits()) {
        component aliasCheck = AliasCheck();
        aliasCheck.in <== out;
    }
}

// out has maxbits() bits: 254 in bn128, 255 in bls12381
// Same as Num2Bits(maxbits()), which already alias-checks its output
template Num2Bits_strict() {
    var nb = maxbits();
    signal input in;
    signal output out[nb];

    component n2b = Num2Bits(nb);
    n2b.in <== in;

    out <== n2b.out;
}

template Bits2Num(n) {
    signal input in[n];
    signal output out;
    var lc1=0;

    var e2 = 1;
    for (var i = 0; i<n; i++) {
        in[i] * (in[i] - 1) === 0;
        lc1 += in[i] * e2;
        e2 = e2 + e2;
    }

    out <== lc1;
}

// in has maxbits() bits: 254 in bn128, 255 in bls12381
template Bits2Num_strict() {
    var nb = maxbits();
    signal input in[nb];
    signal output out;

    component aliasCheck = AliasCheck();
    component b2n = Bits2Num(nb);

    for (var i=0; i<nb; i++) {
        b2n.in[i] <== in[i];
        aliasCheck.in[i] <== in[i];
    }

    out <== b2n.out;
}

// out is the n bits of 2^n - in, and all zeros if in is 0.
// Requires n < maxbits(), so that 2^n is below the prime and out is the only n-bit representation
// of 2^n - in. With n == maxbits(), 2^n is reduced and the template would return
// (2^n mod p) - in, which is not a negation modulo 2^n. Wider instances are refused at compile time.
template Num2BitsNeg(n) {
    signal input in;
    signal output out[n];
    var lc1=0;

    assert(n < maxbits());

    component isZero;

    isZero = IsZero();

    var neg0 = in == 0 ? 0 : 2**n - in; // Fix to meet specification
    var neg = n == 0 ? 0 : neg0;

    for (var i = 0; i<n; i++) {
        out[i] <-- (neg >> i) & 1;
        out[i] * (out[i] -1 ) === 0;
        lc1 += out[i] * 2**i;
    }

    isZero.in <== in;



    lc1 + isZero.out * 2**n === 2**n - in;
}
