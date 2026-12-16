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

include "../../sha256/maj.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/sha256/maj.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** Maj_t_bin(n): Maj_t(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as Maj_t; see its description in the original file.
        - Input: a -> BinaryNumber(n) bus
        - Input: b -> BinaryNumber(n) bus
        - Input: c -> BinaryNumber(n) bus
        - Output: out -> BinaryNumber(n) bus
*/

template Maj_t_bin(n) {
    BinaryNumber(n) input a;
    BinaryNumber(n) input b;
    BinaryNumber(n) input c;
    BinaryNumber(n) output out;

    component t = Maj_t(n);
    t.a <== a.bits;
    t.b <== b.bits;
    t.c <== c.bits;
    out.bits <== t.out;
}
