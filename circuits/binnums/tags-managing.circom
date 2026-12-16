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

include "../tags-managing.circom";
include "../buses.circom";

// BinaryNumber versions of the templates of circuits/tags-managing.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** BinaryCheckArray_bin(n): BinaryCheckArray(n) with its bit-array ports as BinaryNumber buses.
        Same constraints as BinaryCheckArray; see its description in the original file.
        - Output: out -> BinaryNumber(n) bus
*/

template BinaryCheckArray_bin(n) {
    input signal in[n];
    BinaryNumber(n) output out;

    component t = BinaryCheckArray(n);
    t.in <== in;
    out.bits <== t.out;
}
