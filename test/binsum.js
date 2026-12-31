const chai = require("chai");
const path = require("path");

const { forEachCurve } = require("./helpers/curves");

const Scalar = require("ffjavascript").Scalar;

const assert = chai.assert;

function toBits(x, n) {
    const res = [];
    for (let i = 0; i < n; i++) res.push((x >> BigInt(i)) & 1n);
    return res;
}

async function shouldNotCompile(curve, file) {
    let compiled = false;
    try {
        await curve.tester(path.join(__dirname, "circuits", file));
        compiled = true;
    } catch (err) {
        if (!err.message.includes("compiler error")) throw err;
    }
    if (compiled) throw new Error(file + " should not compile");
}

forEachCurve("Binary sum test", function (curve) {
    const Fr = curve.F;
    this.timeout(100000000);

    it("Should create a constant circuit", async () => {
        const circuit = await curve.tester(path.join(__dirname, "circuits", "constants_test.circom"));
        await circuit.loadConstraints();
        assert.equal(circuit.nVars, 2);
        assert.equal(circuit.constraints.length, 1);

        const witness = await circuit.calculateWitness({ "in": Fr.toString(Fr.e("0xd807aa98"))}, true);

        assert(Fr.eq(Fr.e(witness[0]),Fr.e(1)));
        assert(Fr.eq(Fr.e(witness[1]),Fr.e("0xd807aa98")));
    });
    it("Should create a sum circuit", async () => {
        const circuit = await curve.tester(path.join(__dirname, "circuits", "sum_test.circom"));
        await circuit.loadConstraints();

        // assert.equal(circuit.constraints.length, 97);  // 32 (in1) + 32(in2) + 32(out) + 1 (carry) with --O2
        assert.equal(circuit.constraints.length, 101);  // 32 (in1) + 32(in2) + 32(out) + 1 (carry) + 4 linear with --O1

        const witness = await circuit.calculateWitness({ "a": "111", "b": "222" }, true);

        assert(Fr.eq(Fr.e(witness[0]),Fr.e(1)));
        assert(Fr.eq(Fr.e(witness[1]),Fr.e("333")));
    });
    it("Should add at the largest sum below the prime, which takes maxbits() bits", async () => {
        // The number of 252-bit values whose sum is always below the prime
        const ops = Number(curve.p / (1n << 252n));
        const ones = (1n << 252n) - 1n;
        const circuit = await curve.tester(path.join(__dirname, "circuits", "binsum_max_test.circom"));
        const mixed = Array(ops).fill(0n);
        mixed[0] = ones;
        mixed[ops - 1] = 12345678901234567890n;
        for (const vals of [Array(ops).fill(ones), mixed, Array(ops).fill(0n)]) {
            const w = await circuit.calculateWitness({ in: vals.map((v) => toBits(v, 252)) }, true);
            await circuit.checkConstraints(w);
            const sum = vals.reduce((x, y) => x + y, 0n);
            await circuit.assertOut(w, { out: toBits(sum, curve.nBits) });
        }
    });
    it("Should refuse widths at which the sum could reach the prime", async () => {
        // BinSum(251, 7) in bn128 and BinSum(251, 15) in bls12381 used to compile with 251 output
        // bits and return the sum minus p when every input was 2^251 - 1.
        await shouldNotCompile(curve, "binsum_wide_test.circom");
    });
});
