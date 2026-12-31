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

    // 2**n is the largest power of two below the prime, so n = maxbits() - 1 is the widest
    // width that the template accepts. There its result is exactly 2**n - in as an integer.
    const n = curve.nBits - 1;
    const powN = Scalar.shl(1, n);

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

    it("Should return exactly 2**n - in at the widest allowed width", async () => {
        // The last two are the largest result, 2**n - 1, and the largest input, which gives 0
        for (const v of [1, 3, 17, Scalar.sub(powN, 1), powN]) {
            const w = await cir.calculateWitness({in8: 1, inMax: v}, true);
            await cir.checkConstraints(w);
            await cir.assertOut(w, {outMax: getBits(Scalar.sub(powN, v), n)}, true);
        }
    });

    it("Should not satisfy an input whose negation needs more than n bits", async () => {
        for (const [i8, iMax] of [[257, 1], [1000, 1], [1, Scalar.add(powN, 1)]]) {
            let satisfied = false;
            try {
                await cir.calculateWitness({in8: i8, inMax: iMax}, true);
                satisfied = true;
            } catch(err) {
                assert(err.message.includes("Assert Failed"), err.message);
            }
            assert(!satisfied, "2**n - in does not fit in n bits");
        }
    });

    it("Should refuse n = maxbits() at compile time", async () => {
        // Num2BitsNeg(254) in bn128 and Num2BitsNeg(255) in bls12381 used to compile and return
        // (2**n mod p) - in instead of 2**n - in.
        let compiled = false;
        try {
            await curve.tester(path.join(__dirname, "circuits", "bitify_neg_wide_test.circom"));
            compiled = true;
        } catch (err) {
            if (!err.message.includes("compiler error")) throw err;
        }
        assert(!compiled, "bitify_neg_wide_test.circom should not compile");
    });
});
