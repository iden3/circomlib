const path = require("path");
const Scalar = require("ffjavascript").Scalar;
const { forEachCurve } = require("../helpers/curves");


// Sign_bin requires the bus tag unique, so the test circuit gets a field value and
// decomposes it with Num2Bin(maxbits()). Non-canonical bit patterns (the bits of q, or
// all ones, which the array test feeds to Sign) cannot reach Sign_bin.

forEachCurve("Sign test (binnums)", function (curve) {
    const q = curve.p;
    let circuit;
    this.timeout(100000);

    before( async() => {
        circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "sign_test.circom"));
    });

    const cases = [
        ["0", Scalar.e(0), 0],
        ["3", Scalar.e(3), 0],
        ["q/2", Scalar.shr(q, 1), 0],
        ["q/2+1", Scalar.add(Scalar.shr(q, 1), 1), 1],
        ["q-1", Scalar.sub(q, 1), 1],
    ];

    for (const [name, v, sign] of cases) {
        it("Sign of " + name, async () => {
            const w = await circuit.calculateWitness({in: v}, true);
            await circuit.checkConstraints(w);
            await circuit.assertOut(w, {sign: sign});
        });
    }
});
