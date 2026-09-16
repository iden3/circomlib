const chai = require("chai");
const path = require("path");

const assert = chai.assert;

const Scalar = require("ffjavascript").Scalar;

const { forEachCurve } = require("./helpers/curves");

function getBits(v, n) {
    const res = [];
    for (let i=0; i<n; i++) {
        res.push(Scalar.isOdd(Scalar.shr(Scalar.e(v), i)) ? 1 : 0);
    }
    return res;
}

forEachCurve("Bitify strict test", function (curve) {
    this.timeout(100000);

    const n = curve.nBits;                         // maxbits() for this field
    const q = curve.p;
    const F = curve.F;
    const allOnes = Scalar.sub(Scalar.shl(1, n), 1);

    let cir;
    before( async() => {
        cir = await curve.tester(path.join(__dirname, "circuits", "bitify_strict_test.circom"));
    });

    async function shouldNotSatisfy(input) {
        try {
            await cir.calculateWitness(input, true);
            assert(false, "the alias check should reject " + JSON.stringify(input.inb.length));
        } catch(err) {
            assert(err.message.includes("Assert Failed"), err.message);
        }
    }

    it("Num2Bits_strict should decompose any field element", async () => {
        for (const v of [0, 1, 3, F.e(-1)]) {
            const w = await cir.calculateWitness({in: v, inb: getBits(0, n)}, true);
            await cir.checkConstraints(w);
            await cir.assertOut(w, {bits: getBits(v, n)}, true);
        }
    });

    it("Bits2Num_strict should recompose bits below the prime", async () => {
        for (const v of [0, 1, 3, F.e(-1)]) {
            const w = await cir.calculateWitness({in: 0, inb: getBits(v, n)}, true);
            await cir.checkConstraints(w);
            await cir.assertOut(w, {num: F.e(v)}, true);
        }
    });

    it("Bits2Num_strict should not satisfy the bits of the prime", async () => {
        await shouldNotSatisfy({in: 0, inb: getBits(q, n)});
    });

    it(`Bits2Num_strict should not satisfy ${n} ones`, async () => {
        await shouldNotSatisfy({in: 0, inb: getBits(allOnes, n)});
    });
});

forEachCurve("Num2BitsNeg test", function (curve) {
    this.timeout(100000);

    const n = curve.nBits;                         // maxbits() for this field
    const q = curve.p;

    // 2**n is above the prime, so it is reduced. Num2BitsNeg(maxbits()) therefore
    // negates against that reduced value, not against 2**n itself.
    const powN = Scalar.mod(Scalar.shl(1, n), q);

    let cir;
    before( async() => {
        cir = await curve.tester(path.join(__dirname, "circuits", "bitify_neg_test.circom"));
    });

    it("Should return the n bits of 2**n - in", async () => {
        for (const v of [1, 3, 17, 255, 256]) {
            const w = await cir.calculateWitness({in8: v, inMax: 1}, true);
            await cir.checkConstraints(w);
            await cir.assertOut(w, {out8: getBits(Scalar.sub(256, v), 8)}, true);
        }
    });

    it("Should return all zeros for an input of 0", async () => {
        const w = await cir.calculateWitness({in8: 0, inMax: 0}, true);
        await cir.checkConstraints(w);
        await cir.assertOut(w, {out8: getBits(0, 8), outMax: getBits(0, n)}, true);
    });

    it("Should negate against the reduced 2**n at the full width", async () => {
        for (const v of [1, 3, 17]) {
            const w = await cir.calculateWitness({in8: 1, inMax: v}, true);
            await cir.checkConstraints(w);
            await cir.assertOut(w, {outMax: getBits(Scalar.sub(powN, v), n)}, true);
        }
    });

    it("Should not satisfy an input whose negation needs more than n bits", async () => {
        for (const v of [257, 1000]) {
            try {
                await cir.calculateWitness({in8: v, inMax: 1}, true);
                assert(false, "2**8 - " + v + " does not fit in 8 bits");
            } catch(err) {
                assert(err.message.includes("Assert Failed"), err.message);
            }
        }
    });
});
