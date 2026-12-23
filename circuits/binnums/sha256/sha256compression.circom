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

include "../../sha256/sha256compression.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/sha256/sha256compression.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** Sha256compression_bin(): Sha256compression() with its bit-array ports as BinaryNumber buses.
        Same constraints as Sha256compression; see its description in the original file.
        - Input: hin -> BinaryNumber(256) bus
        - Input: inp -> BinaryNumber(512) bus
        - Output: out -> BinaryNumber(256) bus
*/

template Sha256compression_bin() {
    BinaryNumber(256) input hin;
    BinaryNumber(512) input inp;
    BinaryNumber(256) output out;

    component t = Sha256compression();
    t.hin <== hin.bits;
    t.inp <== inp.bits;
    out.bits <== t.out;
}
