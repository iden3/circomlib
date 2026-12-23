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

include "../pedersen.circom";
include "../buses.circom";

// BinaryNumber versions of the templates of circuits/pedersen.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** Window4_bin(): Window4() with its bit-array ports as BinaryNumber buses.
        Same constraints as Window4; see its description in the original file.
        - Input: in -> BinaryNumber(4) bus
*/

template Window4_bin() {
    BinaryNumber(4) input in;
    input Point {base, min_scalar, max_scalar, babymontgomery} base;
    output Point {base, pedersen_min_scalar, pedersen_max_scalar, babymontgomery} pout;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout8;

    component t = Window4();
    t.in <== in.bits;
    t.base <== base;
    pout <== t.pout;
    pout8 <== t.pout8;
}

/*
*** Segment_bin(nWindows, Id): Segment(nWindows, Id) with its bit-array ports as BinaryNumber buses.
        Same constraints as Segment; see its description in the original file.
        - Input: in -> BinaryNumber(nWindows*4) bus
*/

template Segment_bin(nWindows, Id) {
    BinaryNumber(nWindows*4) input in;
    input Point {insubgroupl, babyedwards} base;
    output Point {insubgroupl, babyedwards} pout;

    component t = Segment(nWindows, Id);
    t.in <== in.bits;
    t.base <== base;
    pout <== t.pout;
}

/*
*** Pedersen_bin(n): Pedersen(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as Pedersen; see its description in the original file.
        - Input: in -> BinaryNumber(n) bus
*/

template Pedersen_bin(n) {
    BinaryNumber(n) input in;
    output Point {pedersen, babyedwards} pout;

    component t = Pedersen(n);
    t.in <== in.bits;
    pout <== t.pout;
}
