const chai = require("chai");
const path = require("path");

const { forEachCurve } = require("../helpers/curves");

const Scalar = require("ffjavascript").Scalar;

const assert = chai.assert;

forEachCurve("Binary sum test (binnums)", function (curve) {
    const Fr = curve.F;
    this.timeout(100000000);

    it("Should create a constant circuit", async () => {
        const circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "constants_test.circom"));
        await circuit.loadConstraints();
        assert.equal(circuit.nVars, 2);
        assert.equal(circuit.constraints.length, 1);

        const witness = await circuit.calculateWitness({ "in": Fr.toString(Fr.e("0xd807aa98"))}, true);

        assert(Fr.eq(Fr.e(witness[0]),Fr.e(1)));
        assert(Fr.eq(Fr.e(witness[1]),Fr.e("0xd807aa98")));
    });
    it("Should create a sum circuit", async () => {
        const circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "binsum_test.circom"));
        await circuit.loadConstraints();

        // assert.equal(circuit.constraints.length, 97);  // 32 (in1) + 32(in2) + 32(out) + 1 (carry) with --O2
        assert.equal(circuit.constraints.length, 101);  // 32 (in1) + 32(in2) + 32(out) + 1 (carry) + 4 linear with --O1

        const witness = await circuit.calculateWitness({ "a": "111", "b": "222" }, true);

        assert(Fr.eq(Fr.e(witness[0]),Fr.e(1)));
        assert(Fr.eq(Fr.e(witness[1]),Fr.e("333")));
    });
});
