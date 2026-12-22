pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/tags-managing.circom";

// MaxValueCheck and MinMaxValueCheck: constrain the input
// against constant bounds and hand it back tagged with those bounds.

template A(ctmax, ct1, ct2){
    input signal inmax;
    input signal inrange;

    output signal {maxvalue} outmax <== MaxValueCheck(ctmax)(inmax);
    output signal {minvalue,maxvalue} outrange <== MinMaxValueCheck(ct1, ct2)(inrange);

    assert(outmax.maxvalue == ctmax);
    assert(outrange.minvalue == ct1);
    assert(outrange.maxvalue == ct2);
}

component main = A(100, 10, 20);
