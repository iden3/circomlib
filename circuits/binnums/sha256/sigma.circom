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

include "../../sha256/sigma.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/sha256/sigma.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** SmallSigma_bin(ra, rb, rc): SmallSigma(ra, rb, rc) with its bit-array ports as BinaryNumber buses.
        Same constraints as SmallSigma; see its description in the original file.
        - Input: in -> BinaryNumber(32) bus
        - Output: out -> BinaryNumber(32) bus
*/

template SmallSigma_bin(ra, rb, rc) {
    BinaryNumber(32) input in;
    BinaryNumber(32) output out;

    component t = SmallSigma(ra, rb, rc);
    t.in <== in.bits;
    out.bits <== t.out;
}

/*
*** BigSigma_bin(ra, rb, rc): BigSigma(ra, rb, rc) with its bit-array ports as BinaryNumber buses.
        Same constraints as BigSigma; see its description in the original file.
        - Input: in -> BinaryNumber(32) bus
        - Output: out -> BinaryNumber(32) bus
*/

template BigSigma_bin(ra, rb, rc) {
    BinaryNumber(32) input in;
    BinaryNumber(32) output out;

    component t = BigSigma(ra, rb, rc);
    t.in <== in.bits;
    out.bits <== t.out;
}
