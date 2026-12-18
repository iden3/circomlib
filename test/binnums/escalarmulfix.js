const chai = require("chai");
const path = require("path");
const { forEachCurve } = require("../helpers/curves");
const buildBabyjub = require("circomlibjs").buildBabyjub;
const Scalar = require("ffjavascript").Scalar;

const assert = chai.assert;

function print(circuit, w, s) {
    console.log(s + ": " + w[circuit.getSignalIdx(s)]);
}

forEachCurve("Escalarmul test (binnums)", function (curve) {
    let babyJub;
    let Fr;
    let circuit;

    this.timeout(100000);


    before( async() => {
        babyJub = await buildBabyjub(curve.name);
        Fr = babyJub.F;
        circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "escalarmulfix_test.circom"));
    });

    it("Should generate Same escalar mul", async () => {

        const w = await circuit.calculateWitness({"e": 0});

        await circuit.checkConstraints(w);

        await circuit.assertOut(w, {"pout.x": 0, "pout.y": 1}, true);

    });

    it("Should generate Same escalar mul", async () => {

        const w = await circuit.calculateWitness({"e": 1}, true);

        await circuit.checkConstraints(w);

        await circuit.assertOut(w, {"pout.x": Fr.toObject(babyJub.Base8[0]), "pout.y": Fr.toObject(babyJub.Base8[1])});

    });

    it("Should generate scalar mul of a specific constant", async () => {

        const s = Scalar.e("2351960337287830298912035165133676222414898052661454064215017316447594616519");
        const base8 = [
            Fr.e(curve.base8[0]),
            Fr.e(curve.base8[1])
        ];

        const w = await circuit.calculateWitness({"e": s}, true);

        await circuit.checkConstraints(w);

        const expectedRes = babyJub.mulPointEscalar(base8, s);

        await circuit.assertOut(w, {"pout.x": Fr.toObject(expectedRes[0]), "pout.y": Fr.toObject(expectedRes[1])});

    });

    it("Should generate scalar mul of the firsts 50 elements", async () => {

        const base8 = [
            Fr.e(curve.base8[0]),
            Fr.e(curve.base8[1])
        ];

        for (let i=0; i<50; i++) {
            const s = Scalar.e(i);

            const w = await circuit.calculateWitness({"e": s}, true);

            await circuit.checkConstraints(w);

            const expectedRes = babyJub.mulPointEscalar(base8, s);

            await circuit.assertOut(w, {"pout.x": Fr.toObject(expectedRes[0]), "pout.y": Fr.toObject(expectedRes[1])});
        }
    });

    it("If multiply by order should return 0", async () => {

        const w = await circuit.calculateWitness({"e": babyJub.subOrder }, true);

        await circuit.checkConstraints(w);

        await circuit.assertOut(w, {"pout.x": 0, "pout.y": 1});
    });

});

