const chai = require("chai");
const path = require("path");

const { forEachCurve } = require("./helpers/curves");

const buildEddsa = require("circomlibjs").buildEddsa;
const buildBabyjub = require("circomlibjs").buildBabyjub;

const Scalar = require("ffjavascript").Scalar;

const assert = chai.assert;

function print(circuit, w, s) {
    console.log(s + ": " + w[circuit.getSignalIdx(s)]);
}

function buffer2bits(buff) {
    const res = [];
    for (let i=0; i<buff.length; i++) {
        for (let j=0; j<8; j++) {
            if ((buff[i]>>j)&1) {
                res.push(1n);
            } else {
                res.push(0n);
            }
        }
    }
    return res;
}


forEachCurve("EdDSA test", function (curve) {
    let circuit;
    let eddsa;
    let babyJub;
    let F;

    this.timeout(100000);

    before( async () => {
        eddsa = await buildEddsa(curve.name);
        babyJub = await buildBabyjub(curve.name);
        F = babyJub.F;
        circuit = await curve.tester(path.join(__dirname, "circuits", "eddsa_test.circom"));
    });

    // Signs the 10 bytes from 0 to 9 and returns the circuit inputs for it.
    function signedInput() {
        const msg = Buffer.from("00010203040506070809", "hex");

//        const prvKey = crypto.randomBytes(32);

        const prvKey = Buffer.from("0001020304050607080900010203040506070809000102030405060708090001", "hex");

        const pubKey = eddsa.prv2pub(prvKey);

        const pPubKey = babyJub.packPoint(pubKey);

        const signature = eddsa.signPedersen(prvKey, msg);

        const pSignature = eddsa.packSignature(signature);
        const uSignature = eddsa.unpackSignature(pSignature);

        assert(eddsa.verifyPedersen(msg, uSignature, pubKey));

        return {
            A: buffer2bits(pPubKey),
            R8: buffer2bits(pSignature.slice(0, 32)),
            S: buffer2bits(pSignature.slice(32, 64)),
            msg: buffer2bits(msg)
        };
    }

    async function shouldNotSatisfy(input) {
        try {
            await circuit.calculateWitness(input, true);
            assert(false, "the signature should not verify");
        } catch(err) {
            assert(err.message.includes("Assert Failed"), err.message);
        }
    }

    it("Sign a single 10 bytes from 0 to 9", async () => {
        const input = signedInput();

        const w = await circuit.calculateWitness(input, true);

        await circuit.checkConstraints(w);
    });

    it("Detect a tampered message", async () => {
        const input = signedInput();

        input.msg[0] = input.msg[0] === 1n ? 0n : 1n;

        await shouldNotSatisfy(input);
    });

    it("Detect a tampered signature", async () => {
        const input = signedInput();

        input.S[0] = input.S[0] === 1n ? 0n : 1n;

        await shouldNotSatisfy(input);
    });

    it("Detect a signature with S + l, with l the order of the subgroup", async () => {
        const input = signedInput();

        // S + l gives the same point S*B, so only the check S < l rejects it
        let s = 0n;
        for (let i = 0; i < 256; i++) s += input.S[i] << BigInt(i);
        s += curve.subOrder;
        assert(s < (1n << 253n));
        for (let i = 0; i < 256; i++) input.S[i] = (s >> BigInt(i)) & 1n;

        await shouldNotSatisfy(input);
    });

    // In bn128 y has 254 bits and bit 254 of the encoding of a point must be 0.
    // In bls12381 y fills the bits 0..254 and there is no such bit.
    if (curve.name === "bn128") it("Detect a public key with bit 254 set", async () => {
        const input = signedInput();

        assert.equal(input.A[254], 0n);
        input.A[254] = 1n;

        await shouldNotSatisfy(input);
    });
});
