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

include "escalarmul/escalarmul.circom";
include "buses.circom";
include "curves.circom";

/*

*** Pedersen(n): template that performs the Pedersen protocol on the input in, that is the binary representation of a value x using n bits. It calculates the output point of the protocol out in Edwards representation
        - Inputs: in[n] -> binary representation of the scalar
                           requires tag binary
        - Outputs: out[2] -> output curve point in Edwards representation
    
 */

template Pedersen(n) {
    input signal {binary} in[n];
    output Point {babyedwards} pout;

    var nexps = ((n-1) \ 250) + 1;
    var nlastbits = n - (nexps-1)*250;

    component escalarMuls[nexps];

    var PBASE[10][2] = PEDERSEN_BASES();

    var i;
    var j;
    var nexpbits;
    Point {babyedwards} paux; // Auxiliar point [0, 1]
    paux.x <== 0;
    paux.y <== 1;
    for (i=0; i<nexps; i++) {
        nexpbits = (i == nexps-1) ? nlastbits : 250;
        escalarMuls[i] = EscalarMul(nexpbits, PBASE[i]);

        for (j=0; j<nexpbits; j++) {
            escalarMuls[i].in[j] <== in[250*i + j];
        }
	
	
        if (i==0) {
            escalarMuls[i].pin <== paux;
        } else {
            escalarMuls[i].pin <== escalarMuls[i-1].pout;
        }
    }

    escalarMuls[nexps-1].pout ==> pout;
}
