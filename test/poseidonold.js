const chai = require("chai");
const path = require("path");
const { forEachCurve } = require("./helpers/curves");

const buildPoseidon = require("circomlibjs").buildPoseidon;

const assert = chai.assert;

// poseidon_old.circom is the unoptimized formulation of Poseidon, kept beside
// the optimized poseidon.circom. Both must hash to the same value, so the
// expected results below are the ones already pinned in poseidoncircuit.js.
// REFERENCE has the test vectors of the reference implementation: see poseidoncircuit.js.
const REFERENCE = {
    bn128: {
        "1,2": "0x115cc0f5e7d690413df64c6b9662e9cf2a3617f2743245519e19607a4417189a",
        "1,2,3,4": "0x299c867db6c1fdd79dcefa40e4510b9837e60ebb1ce0663dbaa525df65250465"
    },
    bls12381: {
        "1,2": "0x28ce19420fc246a05553ad1e8c98f5c9d67166be2c18e9e4cb4b4e317dd2a78a",
        "1,2,3,4": "0x2a918b9c9f9bd7bb509331c81e297b5707f6fc7393dcee1b13901a0b22202e18"
    }
};

const EXPECTED = {
    bn128: {
        "1,2,0,0,0": "1018317224307729531995786483840663576608797660851238720571059489595066344487",
        "3,4,5,10,23": "13034429309846638789535561449942021891039729847501137143363028890275222221409",
        "1,2": "7853200120776062878684798364095072458815029376092732009249414926327459813530",
        "3,4": "14763215145315200506921711489642608356394854266165572616578112107564877678998"
    },
    bls12381: {
        "1,2,0,0,0": "25620827964374379450573895991389151177697929085201883571025937035675592761894",
        "3,4,5,10,23": "31724319426891226690903165782477442672630717211626883956478142221025595375754",
        "1,2": "18456658763349757341014058622209659766100673761449600566550821987295786346378",
        "3,4": "9121857263248889717119129386564294164674646819927705338053595588409514927734"
    }
};

forEachCurve("Poseidon old Circuit test", function (curve) {
    const expected = EXPECTED[curve.name];
    let poseidon;
    let F;
    let circuit3;
    let circuit5;
    let circuit6;

    this.timeout(1000000);

    before( async () => {
        poseidon = await buildPoseidon(curve.name);
        F = poseidon.F;
        circuit3 = await curve.tester(path.join(__dirname, "circuits", "poseidon_old3_test.circom"));
        circuit5 = await curve.tester(path.join(__dirname, "circuits", "poseidon_old5_test.circom"));
        circuit6 = await curve.tester(path.join(__dirname, "circuits", "poseidon_old6_test.circom"));
    });

    it("Should hash the test vectors of the reference implementation", async () => {
        const reference = REFERENCE[curve.name];

        const w3 = await circuit3.calculateWitness({inputs: [1, 2]}, true);
        await circuit3.assertOut(w3, {out : BigInt(reference["1,2"])});
        assert.equal(F.toObject(poseidon([1, 2])), BigInt(reference["1,2"]));

        const w5 = await circuit5.calculateWitness({inputs: [1, 2, 3, 4]}, true);
        await circuit5.checkConstraints(w5);
        await circuit5.assertOut(w5, {out : BigInt(reference["1,2,3,4"])});
        assert.equal(F.toObject(poseidon([1, 2, 3, 4])), BigInt(reference["1,2,3,4"]));
    });

    it("Should check constrain of hash([1, 2]) t=3", async () => {
        const w = await circuit3.calculateWitness({inputs: [1, 2]}, true);

        const res2 = poseidon([1, 2]);

        assert(F.eq(F.e(expected["1,2"]), F.e(res2)));
        await circuit3.assertOut(w, {out : F.toObject(res2)});
        await circuit3.checkConstraints(w);
    });

    it("Should check constrain of hash([3, 4]) t=3", async () => {
        const w = await circuit3.calculateWitness({inputs: [3, 4]}, true);

        const res2 = poseidon([3, 4]);

        assert(F.eq(F.e(expected["3,4"]), F.e(res2)));
        await circuit3.assertOut(w, {out : F.toObject(res2)});
        await circuit3.checkConstraints(w);
    });

    it("Should check constrain of hash([1, 2]) t=6", async () => {
        const w = await circuit6.calculateWitness({inputs: [1, 2, 0, 0, 0]}, true);

        const res2 = poseidon([1, 2, 0, 0, 0]);

        assert(F.eq(F.e(expected["1,2,0,0,0"]), F.e(res2)));
        await circuit6.assertOut(w, {out : F.toObject(res2)});
        await circuit6.checkConstraints(w);
    });

    it("Should check constrain of hash([3, 4]) t=6", async () => {
        const w = await circuit6.calculateWitness({inputs: [3, 4, 5, 10, 23]}, true);

        const res2 = poseidon([3, 4, 5, 10, 23]);

        assert(F.eq(F.e(expected["3,4,5,10,23"]), F.e(res2)));
        await circuit6.assertOut(w, {out : F.toObject(res2)});
        await circuit6.checkConstraints(w);
    });
});
