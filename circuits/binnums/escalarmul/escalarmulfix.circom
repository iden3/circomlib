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

include "../../escalarmul/escalarmulfix.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/escalarmul/escalarmulfix.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** WindowMulFix_bin(): WindowMulFix() with its bit-array ports as BinaryNumber buses.
        Same constraints as WindowMulFix; see its description in the original file.
        - Input: in -> BinaryNumber(3) bus
*/

template WindowMulFix_bin() {
    BinaryNumber(3) input in;
    input Point {base, min_scalar, max_scalar, babymontgomery} base;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout8;

    component t = WindowMulFix();
    t.in <== in.bits;
    t.base <== base;
    pout <== t.pout;
    pout8 <== t.pout8;
}

/*
*** SegmentMulFix_bin(nWindows, Id): SegmentMulFix(nWindows, Id) with its bit-array ports as BinaryNumber buses.
        Same constraints as SegmentMulFix; see its description in the original file.
        - Input: e -> BinaryNumber(nWindows*3) bus
*/

template SegmentMulFix_bin(nWindows, Id) {
    BinaryNumber(nWindows*3) input e;
    input Point {insubgroupl, babyedwards} base;
    output Point {babyedwards} pout;
    output Point {base, min_scalar, max_scalar, babymontgomery} dbl;

    component t = SegmentMulFix(nWindows, Id);
    t.e <== e.bits;
    t.base <== base;
    pout <== t.pout;
    dbl <== t.dbl;
}

/*
*** EscalarMulFix_bin(n, BASE): EscalarMulFix(n, BASE) with its bit-array ports as BinaryNumber buses.
        Same constraints as EscalarMulFix; see its description in the original file.
        - Input: e -> BinaryNumber(n) bus
*/

template EscalarMulFix_bin(n, BASE) {
    BinaryNumber(n) input e;
    output Point {babyedwards} pout;

    component t = EscalarMulFix(n, BASE);
    t.e <== e.bits;
    pout <== t.pout;
}
