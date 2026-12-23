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

include "../../smt/smtprocessor.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/smt/smtprocessor.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** SMTProcessor_bin(nLevels): SMTProcessor(nLevels) with its bit-array ports as BinaryNumber buses.
        Same constraints as SMTProcessor; see its description in the original file.
        - Input: fnc -> BinaryNumber(2) bus
*/

template SMTProcessor_bin(nLevels) {
    input signal oldRoot;
    input signal siblings[nLevels];
    input signal oldKey;
    input signal oldValue;
    input signal {binary} isOld0;
    input signal newKey;
    input signal newValue;
    BinaryNumber(2) input fnc;
    output signal newRoot;

    component t = SMTProcessor(nLevels);
    t.oldRoot <== oldRoot;
    t.siblings <== siblings;
    t.oldKey <== oldKey;
    t.oldValue <== oldValue;
    t.isOld0 <== isOld0;
    t.newKey <== newKey;
    t.newValue <== newValue;
    t.fnc <== fnc.bits;
    newRoot <== t.newRoot;
}
