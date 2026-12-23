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

include "../../smt/smtlevins.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/smt/smtlevins.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** SMTLevIns_bin(nLevels): SMTLevIns(nLevels) with its bit-array ports as BinaryNumber buses.
        Same constraints as SMTLevIns; see its description in the original file.
        - Output: levIns -> BinaryNumber(nLevels) bus
*/

template SMTLevIns_bin(nLevels) {
    input signal {binary} enabled;
    input signal siblings[nLevels];
    BinaryNumber(nLevels) output levIns;

    component t = SMTLevIns(nLevels);
    t.enabled <== enabled;
    t.siblings <== siblings;
    levIns.bits <== t.levIns;
}
