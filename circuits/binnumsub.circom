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

// The templates and functions in this file are general and work for any prime field


include "bitify.circom";


/*

*** BinSub(n): template that receives two inputs of n bits representing values in[0] and in[1] in binary and returns n bits representing the result of in[0] - in[1]
        - Inputs: in[2][n] -> two arrays representing the values in[0] and in[1] using n bits
                              requires tag binary
        - Output: out[n] -> result of in[0] - in[1] expressed using n bits
                            satisfies tag binary
        - Requires n <= maxbits() - 2. 2^n + in[0] - in[1] is then below 2^(n + 1) < p, so out and
          aux are its only binary representation. From n = maxbits() - 1 it can reach p, and the
          circuit would subtract mod p. Wider instances are refused at compile time.

    Example: BinSub(3)([[1, 0, 1], [1, 1, 1]]) = [0, 1, 1]
    
    
    Main Constraint:
       (in[0][0]     * 2^0  +  in[0][1]     * 2^1  + ..... + in[0][n-1]    * 2^(n-1))  +
       +  2^n
       - (in[1][0]     * 2^0  +  in[1][1]     * 2^1  + ..... + in[1][n-1]    * 2^(n-1))
       ===
       out[0] * 2^0  + out[1] * 2^1 +   + out[n-1] *2^(n-1) + aux * 2^n


       out[0]     * (out[0] - 1) === 0
       out[1]     * (out[0] - 1) === 0
       .
       .
       .
       out[n-1]   * (out[n-1] - 1) === 0
       aux * (aux-1) == 0
          
*/

include "bitify.circom";
include "aliascheck.circom";


template BinNumSub(n) {
    BinaryNumber(n) input {unique} in[2];
    BinaryNumber(n) output {unique} out;

    // 2^n + in[0] - in[1] < 2^(n + 1) must stay below p. With n = maxbits() - 1 it does not:
    // BinNumSub(253) in bn128 returned 2^254 - 1 - p for (2^253 - 1) - 0, and an alias check on
    // out and aux then refused the right result.
    assert(n <= maxbits() - 2);

    signal {binary} aux;

    var lin = 2**n;
    var lout = 0;

    var i;

    for (i=0; i<n; i++) {
        lin = lin + in[0].bits[i]*(2**i);
        lin = lin - in[1].bits[i]*(2**i);
    }

    for (i=0; i<n; i++) {
        out.bits[i] <-- (lin >> i) & 1;

        // Ensure out is binary
        out.bits[i] * (out.bits[i] - 1) === 0;

        lout = lout + out.bits[i]*(2**i);
    }

    aux <-- (lin >> n) & 1;
    aux*(aux-1) === 0;
    lout = lout + aux*(2**n);

    // Ensure the sum;
    lin === lout;
}
