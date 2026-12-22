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
pragma prime bn128, bls12381;

include "../../escalarmul/escalarmulany.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/escalarmul/escalarmulany.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** SegmentMulAny_bin(n, Id): SegmentMulAny(n, Id) with its bit-array ports as BinaryNumber buses.
        Same constraints as SegmentMulAny; see its description in the original file.
        - Input: e -> BinaryNumber(n) bus
*/

template SegmentMulAny_bin(n, Id) {
    BinaryNumber(n) input e;
    input Point {insubgroupl, babyedwards} pin;
    output Point {babyedwards} pout;
    output Point {base, min_scalar, max_scalar, babymontgomery} dbl;

    component t = SegmentMulAny(n, Id);
    t.e <== e.bits;
    t.pin <== pin;
    pout <== t.pout;
    dbl <== t.dbl;
}

/*
*** EscalarMulAny_bin(n): EscalarMulAny(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as EscalarMulAny; see its description in the original file.
        - Input: e -> BinaryNumber(n) bus
*/

template EscalarMulAny_bin(n) {
    BinaryNumber(n) input e;
    input Point {insubgroupl, babyedwards} pin;
    output Point {babyedwards} pout;

    component t = EscalarMulAny(n);
    t.e <== e.bits;
    t.pin <== pin;
    pout <== t.pout;
}

/*
*** EscalarMulAnyOrUnit_bin(n): EscalarMulAnyOrUnit(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as EscalarMulAnyOrUnit; see its description in the original file.
        - Input: e -> BinaryNumber(n) bus
*/

template EscalarMulAnyOrUnit_bin(n) {
    BinaryNumber(n) input e;
    input Point {insubgrouplorunit, babyedwards} pin;
    output Point {babyedwards} pout;

    component t = EscalarMulAnyOrUnit(n);
    t.e <== e.bits;
    t.pin <== pin;
    pout <== t.pout;
}
