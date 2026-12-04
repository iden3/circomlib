const path = require("path");
const Scalar = require("ffjavascript").Scalar;
const wasm_tester = require("circom_tester").wasm;

const q = Scalar.fromString("21888242871839275222246405745257275088548364400416034343698204186575808495617");

// Sign_bin requires the bus tag unique, so the test circuit gets a field value and
// decomposes it with Num2Bin(254). Non-canonical bit patterns (the bits of q, or of
// 2^254 - 1, which the array test feeds to Sign) cannot reach Sign_bin.

describe("Sign test (binnums)", function() {
    let circuit;
    this.timeout(100000);

    before( async() => {
        circuit = await wasm_tester(path.join(__dirname, "..", "circuits", "binnums", "sign_test.circom"));
    });

    const cases = [
        ["0", Scalar.e(0), 0],
        ["3", Scalar.e(3), 0],
        ["q/2", Scalar.shr(q, 1), 0],
        ["q/2+1", Scalar.add(Scalar.shr(q, 1), 1), 1],
        ["q-1", Scalar.sub(q, 1), 1],
    ];

    for (const [name, v, sign] of cases) {
        it("Sign of " + name, async () => {
            const w = await circuit.calculateWitness({in: v}, true);
            await circuit.checkConstraints(w);
            await circuit.assertOut(w, {sign: sign});
        });
    }
});
