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

// Signatures of the bytes from 0 to 9 made without the secret key of A. The first three "bits" of S
// are not 0 or 1, and the others are 0. The verifier accepted them when it did not check S.
//
// The bls12381 one was made before the Pedersen bases of bls12381 changed. The hash is now
// different, so the verifier refuses it with or without the check of S, and it does not test the
// check. Its test is pending until the signature is made again with the new bases.
const FORGED = {
    bn128: {
        A: "e4aa413191a7ded630c42fb2fe116510d538515989e1cd91c575a5924eb41095",
        R8: "8e3bd2dda489fc0f1d4b694c8ed85fae12f0313b0b87e2de82409263e73959b0",
        S: [
            14804749100591147024439803604832683293775437501260621919515627326581011895175n,
            6036134910647213497193211431828356711068378557225290189919502536173499407863n,
            11083491634995505846448944198395149659343572709903742094472374725960371841094n
        ]
    },
    bls12381: {
        A: "45de078a8fea3626f38c746fa61b37b02b22315c2ffac35a236aa8e9767d026f",
        R8: "a5a454a7f1be4fd190d78d5cd2febfa76f319eecc049752cd6bb848234ec16ce",
        S: [
            42794034840700655489903781347771583543724050459830361530943994627238322088559n,
            16839565308448651970643048141221868344533994001438460140730386738460741723651n,
            7740460242114734515817161090471527951152433552227633051667909891837137844577n
        ]
    }
};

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

    // Pending in bls12381: see FORGED
    (curve.name === "bn128" ? it : it.skip)("Detect a forged signature whose S is not made of bits", async () => {
        const forged = FORGED[curve.name];
        const S = Array(256).fill(0n);
        for (let i = 0; i < 3; i++) S[i] = forged.S[i];

        await shouldNotSatisfy({
            A: buffer2bits(Buffer.from(forged.A, "hex")),
            R8: buffer2bits(Buffer.from(forged.R8, "hex")),
            S: S,
            msg: buffer2bits(Buffer.from("00010203040506070809", "hex"))
        });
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
