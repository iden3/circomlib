const chai = require("chai");
const path = require("path");

const wasm_tester = require("circom_tester").wasm;

const F1Field = require("ffjavascript").F1Field;
const Scalar = require("ffjavascript").Scalar;
exports.p = Scalar.fromString("21888242871839275222246405745257275088548364400416034343698204186575808495617");
const Fr = new F1Field(exports.p);

const assert = chai.assert;

function toBits(x, n) {
    const res = [];
    for (let i = 0; i < n; i++) res.push((x >> BigInt(i)) & 1n);
    return res;
}

async function shouldNotCompile(file) {
    let compiled = false;
    try {
        await wasm_tester(path.join(__dirname, "circuits", file));
        compiled = true;
    } catch (err) {
        if (!err.message.includes("compiler error")) throw err;
    }
    if (compiled) throw new Error(file + " should not compile");
}

describe("Binary sum test", function () {
    this.timeout(100000000);

    it("Should create a constant circuit", async () => {
        const circuit = await wasm_tester(path.join(__dirname, "circuits", "constants_test.circom"));
        await circuit.loadConstraints();
        assert.equal(circuit.nVars, 2);
        assert.equal(circuit.constraints.length, 1);

        const witness = await circuit.calculateWitness({ "in": Fr.toString(Fr.e("0xd807aa98"))}, true);

        assert(Fr.eq(Fr.e(witness[0]),Fr.e(1)));
        assert(Fr.eq(Fr.e(witness[1]),Fr.e("0xd807aa98")));
    });
    it("Should create a sum circuit", async () => {
        const circuit = await wasm_tester(path.join(__dirname, "circuits", "binsum_test.circom"));
        await circuit.loadConstraints();

        // assert.equal(circuit.constraints.length, 97);  // 32 (in1) + 32(in2) + 32(out) + 1 (carry) with --O2
        assert.equal(circuit.constraints.length, 101);  // 32 (in1) + 32(in2) + 32(out) + 1 (carry) + 4 linear with --O1

        const witness = await circuit.calculateWitness({ "a": "111", "b": "222" }, true);

        assert(Fr.eq(Fr.e(witness[0]),Fr.e(1)));
        assert(Fr.eq(Fr.e(witness[1]),Fr.e("333")));
    });
    // The largest sums, 3 * (2^252 - 1), with all inputs at 2^252 - 1 and with a mix of values
    const ones252 = (1n << 252n) - 1n;
    const sums252x3 = [[ones252, ones252, ones252], [ones252, 0n, 12345678901234567890n]];

    it("Should add three 252-bit values, whose sum takes maxbits() bits", async () => {
        const circuit = await wasm_tester(path.join(__dirname, "circuits", "binsum_max_test.circom"));
        for (const vals of sums252x3) {
            const w = await circuit.calculateWitness({ in: vals.map(v => toBits(v, 252)) }, true);
            await circuit.checkConstraints(w);
            const sum = vals.reduce((x, y) => x + y, 0n);
            await circuit.assertOut(w, { out: toBits(sum, 254) });
        }
    });
    it("Should refuse widths at which the sum could reach p", async () => {
        // BinSum(251, 7): 7 * (2^251 - 1) is above p. It used to compile with 251 output
        // bits and return the sum minus p for seven inputs of 2^251 - 1.
        await shouldNotCompile("binsum_wide_test.circom");
    });
    it("Should add three 252-bit values with BinNumSum", async () => {
        const circuit = await wasm_tester(path.join(__dirname, "circuits", "binnumsum_max_test.circom"));
        for (const vals of sums252x3) {
            const w = await circuit.calculateWitness({ in: vals }, true);
            await circuit.checkConstraints(w);
            await circuit.assertOut(w, { out: vals.reduce((x, y) => x + y, 0n) });
        }
    });
    it("Should refuse widths at which the sum of BinNumSum could reach p", async () => {
        // BinNumSum(251, 7), as BinSum(251, 7) above
        await shouldNotCompile("binnumsum_wide_test.circom");
    });
});
