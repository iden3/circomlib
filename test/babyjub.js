const chai = require("chai");
const path = require("path");

const { blake512 } = require('@noble/hashes/blake1');
const buildEddsa = require("circomlibjs").buildEddsa;
const buildBabyjub = require("circomlibjs").buildBabyjub;

const assert = chai.assert;

const { forEachCurve, CURVES } = require("./helpers/curves");
const utils = require("ffjavascript").utils;
const Scalar = require("ffjavascript").Scalar;

forEachCurve("Baby Jub test", function (curve) {
    let eddsa;
    let babyJub;
    let F;
    let circuitAdd;
    let circuitTest;
    let circuitPbk;

    this.timeout(100000);

    before( async() => {

        eddsa = await buildEddsa(curve.name);
        babyJub = await buildBabyjub(curve.name);
        F = eddsa.F;

        circuitAdd = await curve.tester(path.join(__dirname, "circuits", "babyadd_tester.circom"));

        circuitTest = await curve.tester(path.join(__dirname, "circuits", "babycheck_test.circom"));

        circuitPbk = await curve.tester(path.join(__dirname, "circuits", "babypbk_test.circom"));
    });

    it("Should add point (0,1) and (0,1)", async () => {

        const input={
            x1: 0,
            y1: 1,
            x2: 0,
            y2: 1
        };

        const w = await circuitAdd.calculateWitness(input, true);

        await circuitAdd.assertOut(w, {xout: 0, yout: 1});
    });

    // Two tests with known points of Baby Jubjub. The next ones do the same for the curve of each field.
    if (curve.name === "bn128") it("Should add 2 same numbers", async () => {

        const input={
            x1: 17777552123799933955779906779655732241715742912184938656739573121738514868268n,
            y1: 2626589144620713026669568689430873010625803728049924121243784502389097019475n,
            x2: 17777552123799933955779906779655732241715742912184938656739573121738514868268n,
            y2: 2626589144620713026669568689430873010625803728049924121243784502389097019475n
        };

        const w = await circuitAdd.calculateWitness(input, true);

        await circuitAdd.assertOut(w, {
            xout: 6890855772600357754907169075114257697580319025794532037257385534741338397365n,
            yout: 4338620300185947561074059802482547481416142213883829469920100239455078257889n
        });

    });

    if (curve.name === "bn128") it("Should add 2 different numbers", async () => {

        const input={
            x1: 17777552123799933955779906779655732241715742912184938656739573121738514868268n,
            y1: 2626589144620713026669568689430873010625803728049924121243784502389097019475n,
            x2: 16540640123574156134436876038791482806971768689494387082833631921987005038935n,
            y2: 20819045374670962167435360035096875258406992893633759881276124905556507972311n
        };

        const w = await circuitAdd.calculateWitness(input, true);

        await circuitAdd.assertOut(w, {
            xout: 7916061937171219682591368294088513039687205273691143098332585753343424131937n,
            yout: 14035240266687799601661095864649209771790948434046947201833777492504781204499n
        });

    });

    it("Should double and add points of the curve as circomlibjs does", async () => {
        // B, 2*B, 3*B and 5*B, with B the base point
        const b1 = [F.e(curve.base8[0]), F.e(curve.base8[1])];
        const b2 = babyJub.addPoint(b1, b1);
        const b3 = babyJub.addPoint(b2, b1);
        const b5 = babyJub.addPoint(b3, b2);

        for (const [p, q, r] of [[b1, b1, b2], [b1, b2, b3], [b2, b3, b5], [b3, b2, b5]]) {
            const input = {
                x1: F.toObject(p[0]), y1: F.toObject(p[1]),
                x2: F.toObject(q[0]), y2: F.toObject(q[1])
            };
            const w = await circuitAdd.calculateWitness(input, true);
            await circuitAdd.checkConstraints(w);
            await circuitAdd.assertOut(w, {xout: F.toObject(r[0]), yout: F.toObject(r[1])});
        }
    });

    it("Should add a point and its opposite to (0,1)", async () => {
        const input = {
            x1: curve.base8[0], y1: curve.base8[1],
            x2: curve.p - curve.base8[0], y2: curve.base8[1]
        };

        const w = await circuitAdd.calculateWitness(input, true);

        await circuitAdd.assertOut(w, {xout: 0, yout: 1});
    });

    it("Should check the base point is a valid point", async() => {
        const w = await circuitTest.calculateWitness({x: curve.base8[0], y: curve.base8[1]}, true);

        await circuitTest.checkConstraints(w);
    });

    it("Should check a point of the other curve is an invalid point", async() => {
        const other = CURVES.find((c) => c.name !== curve.name);
        try {
            await circuitTest.calculateWitness({x: other.base8[0] % curve.p, y: other.base8[1] % curve.p}, true);
            assert(false, "Should not be a valid point");
        } catch(err) {
            assert(err.message.includes("Assert Failed"));
        }
    });

    it("Should check (0,1) is a valid point", async() => {
        const w = await circuitTest.calculateWitness({x: 0, y:1}, true);

        await circuitTest.checkConstraints(w);
    });

    it("Should check (1,0) is an invalid point", async() => {
        try {
            await circuitTest.calculateWitness({x: 1, y: 0}, true);
            assert(false, "Should be a valid point");
        } catch(err) {
            assert(err.message.includes("Assert Failed"));
        }
    });

    it("Should extract the public key from the private one", async () => {

        const rawpvk = Buffer.from("0001020304050607080900010203040506070809000102030405060708090021", "hex");
        const pvk    = eddsa.pruneBuffer(blake512(rawpvk).slice(0,32));
        const S      = Scalar.shr(utils.leBuff2int(pvk), 3);

        const A      = eddsa.prv2pub(rawpvk);

        const input = {
            in : S
        };

        const w = await circuitPbk.calculateWitness(input, true);

        await circuitPbk.assertOut(w, {Ax : F.toObject(A[0]), Ay: F.toObject(A[1])});

        await circuitPbk.checkConstraints(w);
    });

    it("Should compute the public key of l - 1, with l the order of the subgroup", async () => {
        // (l - 1) * B = -B
        const w = await circuitPbk.calculateWitness({in: curve.subOrder - 1n}, true);

        await circuitPbk.checkConstraints(w);

        await circuitPbk.assertOut(w, {Ax : curve.p - curve.base8[0], Ay: curve.base8[1]});
    });

});
