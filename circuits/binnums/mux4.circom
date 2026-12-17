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
pragma prime generic;

include "../mux4.circom";
include "../buses.circom";

// BinaryNumber versions of the templates of circuits/mux4.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** Mux4_bin(): Mux4() with its bit-array ports as BinaryNumber buses.
        Same constraints as Mux4; see its description in the original file.
        - Input: s -> BinaryNumber(4) bus
*/

template Mux4_bin() {
    input signal c[16];
    BinaryNumber(4) input s;
    output signal out;

    component t = Mux4();
    t.c <== c;
    t.s <== s.bits;
    out <== t.out;
}

/*
*** MultiMux4_bin(n): MultiMux4(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as MultiMux4; see its description in the original file.
        - Input: s -> BinaryNumber(4) bus
*/

template MultiMux4_bin(n) {
    input signal c[n][16];
    BinaryNumber(4) input s;
    output signal out[n];

    component t = MultiMux4(n);
    t.c <== c;
    t.s <== s.bits;
    out <== t.out;
}
