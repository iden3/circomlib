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

include "../comparators.circom";
include "../buses.circom";

// BinaryNumber versions of the templates of circuits/comparators.circom: each _bin template
// wraps the original one and adds no constraints.

/*
*** CompConstant_bin(n, ct): CompConstant(n, ct) with its bit-array ports as BinaryNumber buses.
        Same constraints as CompConstant; see its description in the original file.
        - Input: in -> BinaryNumber(n) bus
*/

template CompConstant_bin(n, ct) {
    BinaryNumber(n) input in;
    output signal {binary} out;

    component t = CompConstant(n, ct);
    t.in <== in.bits;
    out <== t.out;
}

/*
*** Sign_bin(): Sign() with its bit-array ports as BinaryNumber buses.
        Same constraints as Sign; see its description in the original file.
        - Input: in -> BinaryNumber(maxbits()) bus; requires bus tag unique

    The input requires the bus tag unique (the bits represent a value below the prime, as
    Num2Bin(maxbits()) guarantees). Sign compares the bits as an integer: without the tag,
    the bits of x and of x + p (both valid for x < 2^maxbits() - p) would give opposite signs
    for the same field value.
*/

template Sign_bin() {
    BinaryNumber(maxbits()) input {unique} in;
    output signal {binary} sign;

    component t = Sign();
    t.in <== in.bits;
    sign <== t.sign;
}
