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

include "bitify.circom";
include "aliascheck.circom";


// The templates and functions in this file are general and work for any prime field

/*

*** BinSum(n, ops): template that receives ops inputs of n bits representing values in[0], ..., in[ops-1] in binary and returns n + nbits(ops) bits representing the result of in[0] + ... + in[ops - 1]
        - Inputs: in[ops][n] -> ops arrays representing the values in[0], ... , in[ops - 1] using n bits
                           satisfies tag binary
        - Output: out[n + nbits(ops - 1)] -> result of in[0] + ... + in[ops - 1] expressed using n + nbits(ops) bits
                         satisfies tag binary
        - Requires the largest sum, (2^n - 1) * ops, to be below p. Then lin is the sum itself, nout
          is its width, and out is its only binary representation (alias-checked when it takes
          maxbits() bits). Wider instances are refused at compile time.

    Example: BinSum(3, 3)([[1, 0, 1], [1, 1, 1], [0, 0, 1]]) = [0, 0, 0, 0, 1]
    
    
    Main Constraint:
        in[0][0]     * 2^0  +  in[0][1]     * 2^1  + ..... + in[0][n-1]    * 2^(n-1)  +
        + in[1][0]     * 2^0  +  in[1][1]     * 2^1  + ..... + in[1][n-1]    * 2^(n-1)  +
        + ..
        + in[ops-1][0] * 2^0  +  in[ops-1][1] * 2^1  + ..... + in[ops-1][n-1] * 2^(n-1)  +
        ===
        out[0] * 2^0  + out[1] * 2^1 +   + out[n+e-1] *2(n+e-1)

    To waranty output binarys:

        out[0]     * (out[0] - 1) === 0
        out[1]     * (out[0] - 1) === 0
        .
        .
        .  
        out[n+e-1] * (out[n+e-1] - 1) == 0
          
*/

template BinNumSum(n, ops) {
    var nout = nbits((2**n -1)*ops);
    BinaryNumber(n) input {unique} in[ops];
    BinaryNumber(nout) output {unique} out;
    assert(n + nbits(ops) <= maxbits());
    // The largest sum must be below p. The assert above keeps 2^n below p, but the product can
    // still reach p, and then it is reduced: dividing it by ops gives back 2^n - 1 only if it was
    // not. Without this, BinNumSum(251, 7) in bn128 got nout = 251 and returned the sum minus p.
    assert(((2**n - 1) * ops) \ ops == 2**n - 1);
    assert(nout <= maxbits());

    var lin = 0;
    var lout = 0;

    var k;
    var j;

    var e2;

    e2 = 1;
    for (k=0; k<n; k++) {
        for (j=0; j<ops; j++) {
            lin += in[j].bits[k] * e2;
        }
        e2 = e2 + e2;
    }

    e2 = 1;
    for (k=0; k<nout; k++) {
        out.bits[k] <-- (lin >> k) & 1;

        // Ensure out is binary
        out.bits[k] * (out.bits[k] - 1) === 0;

        lout += out.bits[k] * e2;

        e2 = e2+e2;
    }

    // Ensure the sum;

    lin === lout;

    if (nout == maxbits()){
        AliasCheck()(out.bits);
    }
}
