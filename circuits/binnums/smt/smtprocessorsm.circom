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

include "../../smt/smtprocessorsm.circom";
include "../../buses.circom";

// BinaryNumber versions of the templates of circuits/smt/smtprocessorsm.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** SMTProcessorSM_bin(): SMTProcessorSM() with its bit-array ports as BinaryNumber buses.
        Same constraints as SMTProcessorSM; see its description in the original file.
        - Input: fnc -> BinaryNumber(2) bus
*/

template SMTProcessorSM_bin() {
    input signal {binary} xor;
    input signal {binary} is0;
    input signal {binary} levIns;
    BinaryNumber(2) input fnc;
    input SMTProcessorState prev;
    output SMTProcessorState st;

    component t = SMTProcessorSM();
    t.xor <== xor;
    t.is0 <== is0;
    t.levIns <== levIns;
    t.fnc <== fnc.bits;
    t.prev <== prev;
    st <== t.st;
}
