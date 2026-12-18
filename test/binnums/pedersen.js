const chai = require("chai");
const path = require("path");

const Scalar = require("ffjavascript").Scalar;

const { forEachCurve } = require("../helpers/curves");

const buildBabyjub = require("circomlibjs").buildBabyjub;
const buildPedersenHash = require("circomlibjs").buildPedersenHash;


forEachCurve("Double Pedersen test (binnums)", function (curve) {
    let babyJub;
    let Fr;
    let PBASE;
    let circuit;
    this.timeout(100000);
    before( async() => {
        babyJub = await buildBabyjub(curve.name);
        Fr = babyJub.F;
        // The bases of Baby Jubjub
        PBASE =
        [
            [Fr.e("10457101036533406547632367118273992217979173478358440826365724437999023779287"),Fr.e("19824078218392094440610104313265183977899662750282163392862422243483260492317")],
            [Fr.e("2671756056509184035029146175565761955751135805354291559563293617232983272177"),Fr.e("2663205510731142763556352975002641716101654201788071096152948830924149045094")],
            [Fr.e("5802099305472655231388284418920769829666717045250560929368476121199858275951"),Fr.e("5980429700218124965372158798884772646841287887664001482443826541541529227896")],
            [Fr.e("7107336197374528537877327281242680114152313102022415488494307685842428166594"),Fr.e("2857869773864086953506483169737724679646433914307247183624878062391496185654")],
            [Fr.e("20265828622013100949498132415626198973119240347465898028410217039057588424236"),Fr.e("1160461593266035632937973507065134938065359936056410650153315956301179689506")]
        ];
        if (curve.name !== "bn128") {
            // The bases that circomlibjs computes for the curve
            const pedersenHash = await buildPedersenHash(curve.name);
            PBASE = PBASE.map((b, i) => pedersenHash.getBasePoint("blake", i));
        }
        circuit = await curve.tester(path.join(__dirname, "..", "circuits", "binnums", "pedersen_test.circom"));

    });

    it("Should pedersen at zero", async () => {

        let w;

        w = await circuit.calculateWitness({ in: ["0", "0"]}, true);

        await circuit.assertOut(w, {"pout.x": 0, "pout.y": 1});

    });
    it("Should pedersen at one first generator", async () => {
        let w;

        w = await circuit.calculateWitness({ in: ["1", "0"]}, true);

        await circuit.assertOut(w, {"pout.x": Fr.toObject(PBASE[0][0]), "pout.y": Fr.toObject(PBASE[0][1])});

    });
    it("Should pedersen at one second generator", async () => {
        let w;

        w = await circuit.calculateWitness({ in: ["0", "1"]}, true);

        await circuit.assertOut(w, {"pout.x": Fr.toObject(PBASE[1][0]), "pout.y": Fr.toObject(PBASE[1][1])});

    });
    it("Should pedersen at mixed generators", async () => {
        let w;
        w = await circuit.calculateWitness({ in: ["3", "7"]}, true);

        const r = babyJub.addPoint(
            babyJub.mulPointEscalar(PBASE[0], 3),
            babyJub.mulPointEscalar(PBASE[1], 7)
        );

        await circuit.assertOut(w, {"pout.x": Fr.toObject(r[0]), "pout.y": Fr.toObject(r[1])});

    });
    it("Should pedersen all ones", async () => {
        let w;

        const allOnes = Scalar.sub(Scalar.shl(Scalar.e(1), 250), Scalar.e(1));
        w = await circuit.calculateWitness({ in: [allOnes, allOnes]}, true);


        const r2 = babyJub.addPoint(
            babyJub.mulPointEscalar(PBASE[0], allOnes),
            babyJub.mulPointEscalar(PBASE[1], allOnes)
        );

        await circuit.assertOut(w, {"pout.x": Fr.toObject(r2[0]), "pout.y": Fr.toObject(r2[1])});
    });
});
