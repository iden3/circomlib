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

include "compconstant.circom";

// sign is 1 if in, the maxbits() bits of a value (254 in bn128, 255 in bls12381), is above (p-1)/2
template Sign() {
    var nb = maxbits();
    signal input in[nb];
    signal output sign;

    component comp = CompConstant((-1) \ 2); // (p-1)/2

    var i;

    for (i=0; i<nb; i++) {
        comp.in[i] <== in[i];
    }

    sign <== comp.out;
}
