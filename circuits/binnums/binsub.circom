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

include "../binsub.circom";
include "../buses.circom";

// BinaryNumber versions of the templates of circuits/binsub.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** BinSub_bin(n): BinSub(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as BinSub; see its description in the original file.
        - Input: in[2] -> 2 BinaryNumber(n) buses
        - Output: out -> BinaryNumber(n) bus
*/

template BinSub_bin(n) {
    BinaryNumber(n) input in[2];
    BinaryNumber(n) output out;

    component t = BinSub(n);
    for (var i = 0; i < 2; i++) { t.in[i] <== in[i].bits; }
    out.bits <== t.out;
}
