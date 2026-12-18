const chai = require("chai");
const path = require("path");
const { forEachCurve } = require("../helpers/curves");

const Scalar = require("ffjavascript").Scalar;

function print(circuit, w, s) {
    console.log(s + ": " + w[circuit.getSignalIdx(s)]);
}

forEachCurve("EscalarMulAny test (binnums)", function (curve) {
    const Fr = curve.F;
    let circuitEMulAny;

    this.timeout(100000);

    let g;

    before( async() => {
        circuitEMulAny = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "escalarmulany_test.circom"));
        g = [
                Fr.e(curve.base8[0]),
                Fr.e(curve.base8[1])
            ]
    });

    it("Should generate Same escalar mul", async () => {

        const w = await circuitEMulAny.calculateWitness({"e": 1, "p": g});

        await circuitEMulAny.checkConstraints(w);

        await circuitEMulAny.assertOut(w, {"pout.x": g[0], "pout.y": g[1]}, true);

    });

    it("If multiply by order should return 0", async () => {

        const r = Fr.e(curve.subOrder);
        const w = await circuitEMulAny.calculateWitness({"e": r, "p": g});

        await circuitEMulAny.checkConstraints(w);

        await circuitEMulAny.assertOut(w, {"pout.x": 0, "pout.y": 1}, true);

    });

});

