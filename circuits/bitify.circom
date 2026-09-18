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
include "buses.circom";


// The templates and functions of this file only work for any prime field

/*
*** maxbits(): function that returns the number of bits that we use to represent the prime generating the field
        - Inputs: None
        - Outputs: number of bits that we use to represent the field
        
    
    Example: if we consider the prime p = 11, then maxbits() = 4 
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
*** nbits(x): function that returns the number of bits that we need to represent the value x
        - Inputs: x -> field value 
        - Output: number of bits needed to represent x
        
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


/*
*** Num2Bits(n): template that transforms an input into its binary representation using n bits
        - Inputs: in -> field value
        - Output: out[n] -> binary representation of in using n bits
                            satisfies tag binary
         
    Example: Num2Bits(3)(7) = [1, 1, 1]
    Note: in case the input in cannot be represented using n bits then the generated system of constraints does not have any solution for that input. 
          For instance, Num2Bits(3)(10) -> no solution
    Note: if n == maxbits() then 2^n > p, so some field values have two n-bit
          representations (x and x + p). In that case out is alias-checked
          (out represents a value <= p-1), so the representation is unique.
          
*/

template Num2Bits(n) {
    input signal in;
    output signal {binary} out[n];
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

/* 

*** Num2Bits_strict(): template that transforms an input into its binary representation using maxbits() bits
        - Inputs: in -> field value
        - Output: out[maxbits()] -> binary representation of in
                  satisfies tag binary
         
    Example: Assuming p = 11, then Num2Bits_strict()(13) = [0, 1, 0, 0]
    
    This circuit will be deprecated: the circuit Num2Bits(maxbits()) already includes the check
*/

template Num2Bits_strict() {
    
    var max_nbits = maxbits();
    
    input signal in;
    output signal {binary} out[max_nbits];

    // Num2Bits(maxbits()) already alias-checks its output
    component n2b = Num2Bits(max_nbits);
    n2b.in <== in;

    out <== n2b.out;
}

/*

*** Bits2Num(n): template that transforms an input of n bits representing a value x in binary into the decimal representation of x
        - Inputs: in[n] -> binary representation of out using n bits
                           requires tag binary
        - Output: out -> value represented by the input
                         satisfies tag maxbit with out.maxbit =  n
         
    Example: Bits2Num(3)([1, 0, 1]) = 5
          
*/


template Bits2Num(n) {
    input signal {binary} in[n];
    output signal {maxbit} out;
    var lc1=0;

    var e2 = 1;
    for (var i = 0; i<n; i++) {
        lc1 += in[i] * e2;
        e2 = e2 + e2;
    }
    out.maxbit = n;
    out <== lc1;
}


/* 

*** Bits2Num_strict(): template that transforms an input of maxbits() bits representing a value x in binary into the decimal representation of x
        - Inputs: in[maxbits()] -> binary representation of out
                           requires tag binary
        - Output: out -> value represented by the input
                         satisfies tag maxbit with out.maxbit = maxbits()
         
    Unlike Bits2Num, it runs an AliasCheck, so the bits must represent a value below the
    prime. Two bit patterns can otherwise stand for the same field element, and the check
    is what rules the second one out. It is required, not optional.
         
    Example: Assuming p = 11, then Bits2Num_strict()([1, 0, 0, 1]) = 9, while
             Bits2Num_strict()([1, 1, 0, 1]) has no solution, as those bits represent 11

*/

template Bits2Num_strict() {

    var max_nbits = maxbits();

    input signal {binary} in[max_nbits];
    output signal {maxbit} out;

    component aliasCheck = AliasCheck();
    component b2n = Bits2Num(max_nbits);
    
    b2n.in <== in;
    aliasCheck.in <== in;

    out.maxbit = max_nbits;
    out <== b2n.out;
}


/*
*** Num2BitsNeg(n): template that given an input x returns the binary representation of 2 ** n - x using n bits, in case in == 0 then it returns 0
        - Inputs: in -> field value
        - Output: out[n] -> if in != 0 then binary representation of 2 ** n - in using n bits, else 0
                            satisfies tag binary

    Requires n < maxbits(). For n >= maxbits() the integer 2 ** n is not a field element, so
    the template would compute (2 ** n mod p) - in instead, which is neither a negation
    modulo 2 ** n nor modulo p. Such n are rejected at compile time.

    Example: Num2BitsNeg(3)(2) = [0, 1, 1], Num2BitsNeg(3)(8) = [0, 0, 0]
*/

template Num2BitsNeg(n) {
    input signal in;
    output signal {binary} out[n];
    var lc1=0;

    assert(n < maxbits()); // 2 ** n must be a field element, see above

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
