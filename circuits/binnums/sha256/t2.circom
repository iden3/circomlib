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

include "../../sha256/t2.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/sha256/t2.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** T2_bin(): T2() with its bit-array ports as BinaryNumber buses.
        Same constraints as T2; see its description in the original file.
        - Input: a -> BinaryNumber(32) bus
        - Input: b -> BinaryNumber(32) bus
        - Input: c -> BinaryNumber(32) bus
        - Output: out -> BinaryNumber(32) bus
*/

template T2_bin() {
    BinaryNumber(32) input a;
    BinaryNumber(32) input b;
    BinaryNumber(32) input c;
    BinaryNumber(32) output out;

    component t = T2();
    t.a <== a.bits;
    t.b <== b.bits;
    t.c <== c.bits;
    out.bits <== t.out;
}
