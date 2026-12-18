const chai = require("chai");
const path = require("path");
const { forEachCurve } = require("../helpers/curves");
const buildBabyjub = require("circomlibjs").buildBabyjub;

const Scalar = require("ffjavascript").Scalar;

const assert = chai.assert;

function print(circuit, w, s) {
    console.log(s + ": " + w[circuit.getSignalIdx(s)]);
}

forEachCurve("Exponentioation test (binnums)", function (curve) {
    let babyJub;
    let Fr;
    this.timeout(100000);

    before( async () => {
        babyJub = await buildBabyjub(curve.name);
        Fr = babyJub.F;
    });

    it("Should exponentiate g^31", async () => {

        const circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "escalarmul_test.circom"));

        const w = await circuit.calculateWitness({"in": 31});

        await circuit.checkConstraints(w);

        let g = [
            Fr.e(curve.base8[0]),
            Fr.e(curve.base8[1])
        ];

        let c = [Fr.e(0), Fr.e(1)];

        for (let i=0; i<31;i++) {
            c = babyJub.addPoint(c,g);
        }

        await circuit.assertOut(w, {"pout.x": Fr.toObject(c[0]), "pout.y": Fr.toObject(c[1]) });

        const w2 = await circuit.calculateWitness({"in": Scalar.add(Scalar.shl(Scalar.e(1), 252),Scalar.e(1))});

        c = [g[0], g[1]];
        for (let i=0; i<252;i++) {
            c = babyJub.addPoint(c,c);
        }
        c = babyJub.addPoint(c,g);

        await circuit.assertOut(w2, {"pout.x": Fr.toObject(c[0]), "pout.y": Fr.toObject(c[1]) });

    }).timeout(10000000);

    it("Number of constrains for 256 bits", async () => {

        const circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "escalarmul_min_test.circom"));

    }).timeout(10000000);

});
