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

include "../mux3.circom";
include "../buses.circom";

// BinaryNumber versions of the templates of circuits/mux3.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** Mux3_bin(): Mux3() with its bit-array ports as BinaryNumber buses.
        Same constraints as Mux3; see its description in the original file.
        - Input: s -> BinaryNumber(3) bus
*/

template Mux3_bin() {
    input signal c[8];
    BinaryNumber(3) input s;
    output signal out;

    component t = Mux3();
    t.c <== c;
    t.s <== s.bits;
    out <== t.out;
}

/*
*** MultiMux3_bin(n): MultiMux3(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as MultiMux3; see its description in the original file.
        - Input: s -> BinaryNumber(3) bus
*/

template MultiMux3_bin(n) {
    input signal c[n][8];
    BinaryNumber(3) input s;
    output signal out[n];

    component t = MultiMux3(n);
    t.c <== c;
    t.s <== s.bits;
    out <== t.out;
}
