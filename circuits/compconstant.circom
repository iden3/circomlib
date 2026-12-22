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

include "bitify.circom";

// Returns 1 if in (in binary) > ct
//
// in has maxbits() bits: 254 in bn128, 255 in bls12381. They are compared in pairs, from the
// least significant one. If maxbits() is odd, the last pair has only one bit and the other is 0.
// Pair i adds 2^i to sum if it is below the pair of ct, and 2^(nparts+1) - 2^i if it is above,
// so bit nparts of sum is 1 if and only if the most significant pair that differs is above.

template CompConstant(ct) {
    var nb = maxbits();
    var nparts = (nb + 1) \ 2;

    signal input in[nb];
    signal output out;

    signal parts[nparts];
    signal sout;

    var clsb;
    var cmsb;
    var slsb;
    var smsb;

    var sum=0;

    var b = (1 << (nparts + 1)) -1;
    var a = 1;
    var e = 1;
    var i;

    for (i=0;i<nparts; i++) {
        clsb = (ct >> (i*2)) & 1;
        cmsb = (ct >> (i*2+1)) & 1;
        slsb = in[i*2];
        if (i*2+1 < nb) {
            smsb = in[i*2+1];
        } else {
            smsb = 0;
        }

        if ((cmsb==0)&&(clsb==0)) {
            parts[i] <== -b*smsb*slsb + b*smsb + b*slsb;
        } else if ((cmsb==0)&&(clsb==1)) {
            parts[i] <== a*smsb*slsb - a*slsb + b*smsb - a*smsb + a;
        } else if ((cmsb==1)&&(clsb==0)) {
            parts[i] <== b*smsb*slsb - a*smsb + a;
        } else {
            parts[i] <== -a*smsb*slsb + a;
        }

        sum = sum + parts[i];

        b = b -e;
        a = a +e;
        e = e*2;
    }

    sout <== sum;

    // sum < nparts * 2^(nparts+1) <= 2^(nparts+8), as nparts <= 128
    component num2bits = Num2Bits(nparts + 8);

    num2bits.in <== sout;

    out <== num2bits.out[nparts];
}
