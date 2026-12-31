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

include "../../escalarmul/escalarmul.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/escalarmul/escalarmul.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** EscalarMulWindow_bin(base, k): EscalarMulWindow(base, k) with its bit-array ports as BinaryNumber buses.
        Same constraints as EscalarMulWindow; see its description in the original file.
        - Input: sel -> BinaryNumber(4) bus
*/

template EscalarMulWindow_bin(base, k) {
    input Point {babyedwards} pin;
    BinaryNumber(4) input sel;
    output Point {babyedwards} pout;

    component t = EscalarMulWindow(base, k);
    t.pin <== pin;
    t.sel <== sel.bits;
    pout <== t.pout;
}

/*
*** EscalarMul_bin(n, base): EscalarMul(n, base) with its bit-array ports as BinaryNumber buses.
        Same constraints as EscalarMul; see its description in the original file.
        - Input: in -> BinaryNumber(n) bus
*/

template EscalarMul_bin(n, base) {
    BinaryNumber(n) input in;
    input Point {babyedwards} pin;
    output Point {babyedwards} pout;

    component t = EscalarMul(n, base);
    t.in <== in.bits;
    t.pin <== pin;
    pout <== t.pout;
}
