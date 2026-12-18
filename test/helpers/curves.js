// The curves that the library supports, and what the tests need to know of each one.
//
// Every test suite runs once for each curve: its circuits are compiled with
// "circom --prime <name>" and the expected values are computed in the field of that curve.
//
//   forEachCurve("Suite name", function (curve) { ... })
//
// takes the place of describe(...). To run the tests of only some curves:
//
//   CIRCOMLIB_TEST_CURVES=bls12381 npm test

const wasm_tester = require("circom_tester").wasm;
const F1Field = require("ffjavascript").F1Field;

const CURVES = [
    {
        // Name of the prime in circom (--prime) and of the curve in circomlibjs
        name: "bn128",
        // Prime of the field of the circuits: the scalar field of the curve
        p: 21888242871839275222246405745257275088548364400416034343698204186575808495617n,
        // Embedded twisted Edwards curve a*x^2 + y^2 = 1 + d*x^2*y^2
        jub: "Baby Jubjub",
        a: 168700n,
        d: 168696n,
        // Order of its prime subgroup, and the point that generates it
        subOrder: 2736030358979909402780800718157159386076813972158567259200215660948447373041n,
        base8: [
            5299619240641551281634865583518297030282874472190772894086521144482721001553n,
            16950150798460657717958625567821834550301663161624707787222815936182638968203n
        ]
    },
    {
        name: "bls12381",
        p: 52435875175126190479447740508185965837690552500527637822603658699938581184513n,
        jub: "Jubjub",
        a: 52435875175126190479447740508185965837690552500527637822603658699938581184512n, // -1
        d: 19257038036680949359750312669786877991949435402254120286184196891950884077233n, // -(10240/10241)
        subOrder: 6554484396890773809930967563523245729705921265872317281365359162392183254199n,
        base8: [
            28336281903124990867587793011069573392383982287722241916350956173377953689573n,
            39385640392217313770878525135509063452020585410343666726093009378539878503883n
        ]
    }
];

for (const curve of CURVES) {
    // Bits of the prime: maxbits() in the circuits
    curve.nBits = curve.p.toString(2).length;
    // The field of the circuits, on BigInt values
    curve.F = new F1Field(curve.p);
    // The circuit tester, compiling for the prime of the curve
    curve.tester = (circuit, options) => wasm_tester(circuit, Object.assign({ prime: curve.name }, options));
}

function selected() {
    const names = process.env.CIRCOMLIB_TEST_CURVES;
    if (!names) return CURVES;
    const list = names.split(",").map((n) => n.trim()).filter((n) => n.length);
    for (const n of list) {
        if (!CURVES.some((c) => c.name === n)) {
            throw new Error(`CIRCOMLIB_TEST_CURVES: unknown curve "${n}". The curves are ${CURVES.map((c) => c.name).join(", ")}`);
        }
    }
    return CURVES.filter((c) => list.includes(c.name));
}

function forEachCurve(title, fn) {
    for (const curve of selected()) {
        describe(`${title} [${curve.name}]`, function () {
            fn.call(this, curve);
        });
    }
}

module.exports = { CURVES, forEachCurve };
