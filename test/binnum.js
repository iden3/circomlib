const chai = require("chai");
const path = require("path");

const assert = chai.assert;

const Scalar = require("ffjavascript").Scalar;
const utils = require("ffjavascript").utils;

const { forEachCurve } = require("./helpers/curves");

function print(circuit, w, s) {
    console.log(s + ": " + w[circuit.getSignalIdx(s)]);
}

function getBits(v, n) {
    const res = [];
    for (let i=0; i<n; i++) {
        if (Scalar.isOdd(Scalar.shr(v,i))) {
            res.push(1n);
        } else {
            res.push(0n);
        }
    }
    return res;
}


forEachCurve("Binnum test", function (curve) {
    const q = curve.p;
    const F = curve.F;
    const n = curve.nBits; // bits of the prime
    this.timeout(100000);

    let cir;
    before( async() => {

        cir = await curve.tester(path.join(__dirname, "circuits", "binnum_test.circom"));
    });

    it("Satisfy the binnumtest 0", async () => {
        const inp = getBits(0, n);
        await cir.calculateWitness({in: 0, inb: inp, inneg: 0}, true);
    });

    it("Satisfy the binnumtest 3", async () => {
        const inp = getBits(3, n);
        await cir.calculateWitness({in: 3, inb: inp, inneg: 3}, true);
    });

    it("Satisfy the binnumtest q-1", async () => {
        const inp = getBits(F.e(-1), n);
        // console.log(JSON.stringify(utils.stringifyBigInts(inp)));
        await cir.calculateWitness({in: F.e(-1), inb: inp, inneg: 3}, true);
    });

    it("Should not satisfy an input of q", async () => {
        const inp = getBits(q, n);
        try {
            await cir.calculateWitness({in: q, inb: inp, inneg: 0}, true);
            assert(false);
        } catch(err) {
            assert(err.message.includes("Assert Failed"));
        }
    });

    it("Should not satisfy all ones", async () => {
        const allones = Scalar.sub(Scalar.shl(1, n) , 1);
        const inp = getBits(allones , n);
        try {
            await cir.calculateWitness({in: allones, inb: inp, inneg: 0}, true);
            assert(false);
        } catch(err) {
            assert(err.message.includes("Assert Failed"));
        }
    });

});
