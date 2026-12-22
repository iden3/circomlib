pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "curves.circom";

/*
    Parameters of the curve of babyjub.circom.

        a*x^2 + y^2 = 1 + d*x^2*y^2

    The curve is selected by the prime that circom compiles for: Baby Jubjub for bn128 and
    Jubjub for bls12381 (the default). These functions return the values of curves.circom.
*/
function babyjub_a() { return BABYJUB_A(); }
function babyjub_d() { return BABYJUB_D(); }

// Generator G of the full group (order 8*l).
function babyjub_generator() {
    var g[2];
    if (CURVE_ID() == 1) {
        g = [
            995203441582195749578291179787384436505546430278305826713579947235728471134,
            5472060717959818805561601436314318772137091100104008585924551046643952123905
        ];
    } else {
        g = [
            44746807950788659978687200207992930935149218647843500701850233404325651525118,
            11
        ];
    }
    return g;
}

// Base point B = 8*G, generator of the prime-order subgroup (order l).
function babyjub_base8() { return BABYJUB_BASE8(); }
