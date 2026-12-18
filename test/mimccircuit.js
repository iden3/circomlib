const chai = require("chai");
const path = require("path");
const { forEachCurve } = require("./helpers/curves");

const buildMimc7 = require("circomlibjs").buildMimc7;

// The constants of mimc.circom were generated for bn128, so these tests only run for bn128.
forEachCurve("MiMC Circuit test", function (curve) {
    if (curve.name !== "bn128") return;

    let circuit;
    let mimc7;

    this.timeout(100000);

    before( async () => {
        mimc7 = await buildMimc7(curve.name);
        circuit = await curve.tester(path.join(__dirname, "circuits", "mimc_test.circom"));
    });

    it("Should check constrain", async () => {
        const w = await circuit.calculateWitness({x_in: 1, k: 2}, true);

        const res2 = mimc7.hash(1,2,91);

        await circuit.assertOut(w, {out: mimc7.F.toObject(res2)});

        await circuit.checkConstraints(w);
    });
});
