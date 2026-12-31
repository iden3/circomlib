const path = require("path");
const assert = require("chai").assert;
const { forEachCurve } = require("./helpers/curves");
const buildBabyJub = require("circomlibjs").buildBabyjub;


forEachCurve("Point 2 bits test", function (curve) {
    let babyJub;
    let F;
    let circuit;
    this.timeout(100000);
    before( async() => {
        babyJub = await buildBabyJub(curve.name);
        F = babyJub.F;

        circuit = await curve.tester(path.join(__dirname, "circuits", "pointbits_loopback.circom"));
    });

    it("Should do the both convertions for 8Base", async () => {
        const w = await circuit.calculateWitness({ in: [F.toObject(babyJub.Base8[0]), F.toObject(babyJub.Base8[1])]}, true);

        await circuit.checkConstraints(w);
    });
    it("Should do the both convertions for a point with each sign of x", async () => {
        // (x, y) and (-x, y): one of the two has x above (p-1)/2 and the other one has not
        const p = babyJub.mulPointEscalar(babyJub.Base8, 12345);
        const x = F.toObject(p[0]);
        const y = F.toObject(p[1]);

        for (const px of [x, curve.p - x]) {
            const w = await circuit.calculateWitness({ in: [px, y]}, true);

            await circuit.checkConstraints(w);

            // The bits are the ones of the packing of circomlibjs
            const packed = babyJub.packPoint([F.e(px), F.e(y)]);
            const bits = [];
            for (let i = 0; i < 256; i++) bits.push(BigInt((packed[i >> 3] >> (i & 7)) & 1));
            await circuit.assertOut(w, {bits: bits});
            assert(bits.slice(curve.nBits, 255).every((b) => b === 0n));
            assert.equal(bits[255], px > (curve.p - 1n) / 2n ? 1n : 0n);
        }
    });

    it("Should do the both convertions for Zero point", async () => {
        const w = await circuit.calculateWitness({ in: [0, 1]}, true);

        await circuit.checkConstraints(w);
    });
    it("Should refuse an encoding that is not made of bits", async () => {
        const strict = await curve.tester(path.join(__dirname, "circuits", "bits2point_strict_test.circom"));
        const packed = babyJub.packPoint(babyJub.Base8);
        const bits = [];
        for (let i = 0; i < 256; i++) bits.push(BigInt((packed[i >> 3] >> (i & 7)) & 1));

        const w = await strict.calculateWitness({ in: bits }, true);
        await strict.checkConstraints(w);
        await strict.assertOut(w, { out: curve.base8 });

        // The same y: 2*2^0 - 1*2^1 = 0
        const other = bits.slice();
        other[0] += 2n;
        other[1] = curve.F.e(other[1] - 1n);
        let accepted = false;
        try {
            await strict.calculateWitness({ in: other }, true);
            accepted = true;
        } catch (err) {
            assert(err.message.includes("Assert Failed"), err.message);
        }
        assert(!accepted, "the encoding should not be accepted");
    });
});
