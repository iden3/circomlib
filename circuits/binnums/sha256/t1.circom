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

include "../../sha256/t1.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/sha256/t1.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** T1_bin(): T1() with its bit-array ports as BinaryNumber buses.
        Same constraints as T1; see its description in the original file.
        - Input: h -> BinaryNumber(32) bus
        - Input: e -> BinaryNumber(32) bus
        - Input: f -> BinaryNumber(32) bus
        - Input: g -> BinaryNumber(32) bus
        - Input: k -> BinaryNumber(32) bus
        - Input: w -> BinaryNumber(32) bus
        - Output: out -> BinaryNumber(32) bus
*/

template T1_bin() {
    BinaryNumber(32) input h;
    BinaryNumber(32) input e;
    BinaryNumber(32) input f;
    BinaryNumber(32) input g;
    BinaryNumber(32) input k;
    BinaryNumber(32) input w;
    BinaryNumber(32) output out;

    component t = T1();
    t.h <== h.bits;
    t.e <== e.bits;
    t.f <== f.bits;
    t.g <== g.bits;
    t.k <== k.bits;
    t.w <== w.bits;
    out.bits <== t.out;
}
