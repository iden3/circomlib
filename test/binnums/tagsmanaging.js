const chai = require("chai");
const path = require("path");

const assert = chai.assert;

const Scalar = require("ffjavascript").Scalar;
const F1Field = require("ffjavascript").F1Field;
const q = Scalar.fromString("21888242871839275222246405745257275088548364400416034343698204186575808495617");
const F = new F1Field(q);

const wasm_tester = require("circom_tester").wasm;

// The templates of tags-managing.circom reject bad inputs by making the
// constraints unsatisfiable, so the witness calculator stops on an assert.
async function shouldNotSatisfy(cir, input) {
    try {
        await cir.calculateWitness(input, true);
        assert(false, "the constraints should not be satisfiable for " + JSON.stringify(input));
    } catch (err) {
        assert(err.message.includes("Assert Failed"), err.message);
    }
}

describe("Tags managing test (binnums)", function () {
    this.timeout(100000);

    describe("BinaryCheck and BinaryCheckArray_bin", function () {
        let cir;
        before( async() => {
            cir = await wasm_tester(path.join(__dirname, "..", "circuits", "binnums", "tagsmanaging_binary_test.circom"));
        });

        it("Should accept binary values and return them unchanged", async () => {
            const w = await cir.calculateWitness({in: 1, ina: [0, 1, 0]}, true);
            await cir.checkConstraints(w);
            await cir.assertOut(w, {out: 1, outa: [0, 1, 0]}, true);

            const w0 = await cir.calculateWitness({in: 0, ina: [1, 1, 1]}, true);
            await cir.assertOut(w0, {out: 0, outa: [1, 1, 1]}, true);
        });

        it("Should not satisfy a non binary single input", async () => {
            await shouldNotSatisfy(cir, {in: 2, ina: [0, 0, 0]});
        });

        it("Should not satisfy a non binary element of the array", async () => {
            await shouldNotSatisfy(cir, {in: 0, ina: [0, 2, 0]});
            await shouldNotSatisfy(cir, {in: 0, ina: [0, 0, F.e(-1)]});
        });
    });
});
