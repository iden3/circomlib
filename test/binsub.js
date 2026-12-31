const path = require("path");

const Scalar = require("ffjavascript").Scalar;
const { forEachCurve } = require("./helpers/curves");

function toBits(x, n) {
    const res = [];
    for (let i = 0; i < n; i++) res.push((x >> BigInt(i)) & 1n);
    return res;
}

async function shouldNotCompile(curve, file) {
    let compiled = false;
    try {
        await curve.tester(path.join(__dirname, "circuits", file));
        compiled = true;
    } catch (err) {
        if (!err.message.includes("compiler error")) throw err;
    }
    if (compiled) throw new Error(file + " should not compile");
}

function print(circuit, w, s) {
    console.log(s + ": " + w[circuit.getSignalIdx(s)]);
}

async function checkSub(_a,_b, circuit) {
    let a=Scalar.e(_a);
    let b=Scalar.e(_b);
    if (Scalar.lt(a, 0)) a = Scalar.add(a, Scalar.shl(1, 16));
    if (Scalar.lt(b, 0)) b = Scalar.add(b, Scalar.shl(1, 16));
    const w = await circuit.calculateWitness({a: a, b: b}, true);

    let res = Scalar.sub(a, b);
    if (Scalar.lt(res, 0)) res = Scalar.add(res, Scalar.shl(1, 16));

    await circuit.assertOut(w, {out: res});
}

forEachCurve("BinSub test", function (curve) {

    this.timeout(100000);

    let circuit;
    before( async() => {
        circuit = await curve.tester(path.join(__dirname, "circuits", "binsub_test.circom"));
    });

    it("Should check variuos ege cases", async () => {
        await checkSub(0,0, circuit);
        await checkSub(1,0, circuit);
        await checkSub(-1,0, circuit);
        await checkSub(2,1, circuit);
        await checkSub(2,2, circuit);
        await checkSub(2,3, circuit);
        await checkSub(2,-1, circuit);
        await checkSub(2,-2, circuit);
        await checkSub(2,-3, circuit);
        await checkSub(-2,-3, circuit);
        await checkSub(-2,-2, circuit);
        await checkSub(-2,-1, circuit);
        await checkSub(-2,0, circuit);
        await checkSub(-2,1, circuit);
        await checkSub(-2,2, circuit);
        await checkSub(-2,3, circuit);
    });
    it("Should subtract at the widest allowed size", async () => {
        const n = curve.nBits - 2;
        const mod = 1n << BigInt(n);
        const ones = mod - 1n;
        const wide = await curve.tester(path.join(__dirname, "circuits", "binsub_max_test.circom"));
        // The largest difference both ways, a zero one and a small negative one
        for (const [a, b] of [[0n, ones], [ones, 0n], [ones, ones], [5n, 7n]]) {
            const w = await wide.calculateWitness({ in: [toBits(a, n), toBits(b, n)] }, true);
            await wide.checkConstraints(w);
            await wide.assertOut(w, { out: toBits((a - b + mod) % mod, n) });
        }
    });
    it("Should refuse a width at which the result could reach the prime", async () => {
        // BinSub(253) in bn128 and BinSub(254) in bls12381 used to compile and return
        // 2^(n + 1) - 1 - p for (2^n - 1) - 0. The alias check then refused the right result.
        await shouldNotCompile(curve, "binsub_wide_test.circom");
    });


});
