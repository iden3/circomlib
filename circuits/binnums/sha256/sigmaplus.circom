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

include "../../sha256/sigmaplus.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/sha256/sigmaplus.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** SigmaPlus_bin(): SigmaPlus() with its bit-array ports as BinaryNumber buses.
        Same constraints as SigmaPlus; see its description in the original file.
        - Input: in2 -> BinaryNumber(32) bus
        - Input: in7 -> BinaryNumber(32) bus
        - Input: in15 -> BinaryNumber(32) bus
        - Input: in16 -> BinaryNumber(32) bus
        - Output: out -> BinaryNumber(32) bus
*/

template SigmaPlus_bin() {
    BinaryNumber(32) input in2;
    BinaryNumber(32) input in7;
    BinaryNumber(32) input in15;
    BinaryNumber(32) input in16;
    BinaryNumber(32) output out;

    component t = SigmaPlus();
    t.in2 <== in2.bits;
    t.in7 <== in7.bits;
    t.in15 <== in15.bits;
    t.in16 <== in16.bits;
    out.bits <== t.out;
}
