// Writes the circom files with the Poseidon constants of a curve, or checks the ones that exist,
// from the constant tables of circomlibjs. This keeps the circuits and the JavaScript library on
// the same numbers.
//
//   node tools/poseidon_generate_constants.js <curve>            writes the two files of the curve
//   node tools/poseidon_generate_constants.js <curve> --check    compares them with circomlibjs
//
//   curve     files in circuits/                                 functions
//   bn128     poseidon_constants.circom                          POSEIDON_C, _S, _M, _P
//             poseidon_constants_old.circom                      POSEIDON_C, _M
//   bls12381  poseidon_constants_bls12381.circom                 POSEIDON_C_BLS12381, _S_, _M_, _P_
//             poseidon_constants_old_bls12381.circom             POSEIDON_C_BLS12381, _M_
//
// The files of bn128 are the original ones of circomlib and are only checked with this tool:
// writing them again would change their layout but not their numbers.

const fs = require("fs");
const path = require("path");
const { pathToFileURL } = require("url");

const CURVES = {
    bn128: {
        suffix: "",
        fnSuffix: "",
        bits: 254,
        prime: "0x30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001",
        opt: "poseidon_constants_opt.js",
        ref: "poseidon_constants.js"
    },
    bls12381: {
        suffix: "_bls12381",
        fnSuffix: "_BLS12381",
        bits: 255,
        prime: "0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001",
        opt: "poseidon_constants_opt_bls12381.js",
        ref: "poseidon_constants_bls12381.js"
    }
};

const N_ROUNDS_F = 8;
const N_ROUNDS_P = [56, 57, 56, 60, 60, 63, 64, 63, 60, 66, 60, 65, 70, 60, 64, 68];
const T_MIN = 2;
const T_MAX = 17;

// The tables are not in the exports of circomlibjs, so they are loaded by their path
async function loadTable(file) {
    const src = path.join(path.dirname(require.resolve("circomlibjs")), "..", "src", file);
    return (await import(pathToFileURL(src).href)).default;
}

function flat(o) {
    return Array.isArray(o) ? o.flatMap(flat) : [BigInt(o)];
}

function checkShapes(opt, ref) {
    for (let t = T_MIN; t <= T_MAX; t++) {
        const i = t - T_MIN;
        const rp = N_ROUNDS_P[i];
        const expected = {
            "opt C": [opt.C[i].length, t * N_ROUNDS_F + rp],
            "opt S": [opt.S[i].length, rp * (t * 2 - 1)],
            "opt M": [flat(opt.M[i]).length, t * t],
            "opt P": [flat(opt.P[i]).length, t * t],
            "ref C": [ref.C[i].length, t * (N_ROUNDS_F + rp)],
            "ref M": [flat(ref.M[i]).length, t * t]
        };
        for (const k of Object.keys(expected)) {
            if (expected[k][0] !== expected[k][1]) {
                throw new Error(`t=${t}: ${k} has ${expected[k][0]} values, expected ${expected[k][1]}`);
            }
        }
    }
}

function hex(v) {
    return "0x" + BigInt(v).toString(16);
}

function formatArray(o, indent) {
    if (!Array.isArray(o)) return indent + hex(o);
    return indent + "[\n" + o.map((e) => formatArray(e, indent + "    ")).join(",\n") + "\n" + indent + "]";
}

function formatFunction(name, table) {
    let s = `function ${name}(t) {\n`;
    for (let t = T_MIN; t <= T_MAX; t++) {
        s += (t == T_MIN ? "    if" : " else if") + ` (t==${t}) {\n`;
        s += "        return\n" + formatArray(table[t - T_MIN], "        ") + ";\n";
        s += "    }";
    }
    // Every branch must return the same number of dimensions
    const zero = Array.isArray(table[0][0]) ? "[[0]]" : "[0]";
    s += ` else {\n        assert(0);\n        return ${zero};\n    }\n}\n`;
    return s;
}

function header(curve, what) {
    return [
        `// Poseidon constants for the scalar field of ${curve} (${CURVES[curve].bits} bits):`,
        `// p = ${CURVES[curve].prime}`,
        "//",
        `// ${what}`,
        "//",
        "// The round constants and the MDS matrices are the ones of the reference script",
        "// https://extgit.iaik.tugraz.at/krypto/hadeshash/-/blob/master/code/generate_parameters_grain.sage",
        `// used like so: sage generate_parameters_grain.sage 1 0 ${CURVES[curve].bits} <t> 8 <RP> ${CURVES[curve].prime}`,
        "// with t from 2 to 17 and RP the number of partial rounds of each t (N_ROUNDS_P in poseidon.circom).",
        "//",
        "// This file is written by tools/poseidon_generate_constants.js from the constant tables of",
        "// circomlibjs, which computes them with a JavaScript port of that script. Do not edit it by hand.",
        "",
        "pragma circom 2.3.0;",
        "// poseidon.circom includes the constants of both curves and uses the ones of the prime it compiles for",
        "pragma prime bn128, bls12381;",
        "",
        ""
    ].join("\n");
}

// Reads the numbers of each branch "t == N" of a function of a circom constants file
function parseFunction(src, name) {
    const start = src.search(new RegExp(`function\\s+${name}\\s*\\(`));
    if (start < 0) throw new Error(`function ${name} not found`);
    const next = src.indexOf("\nfunction ", start + 1);
    const body = src.slice(start, next < 0 ? src.length : next);
    const parts = body.split(/\(\s*t\s*==\s*(\d+)\s*\)/);
    const res = {};
    for (let i = 1; i < parts.length; i += 2) {
        const branch = parts[i + 1];
        const open = branch.indexOf("{");
        const close = branch.indexOf("}", open);
        res[parts[i]] = (branch.slice(open + 1, close).match(/0x[0-9a-fA-F]+|\d+/g) || []).map(BigInt);
    }
    return res;
}

function compare(file, name, table, problems) {
    const parsed = parseFunction(fs.readFileSync(file, "utf8"), name);
    let n = 0;
    for (let t = T_MIN; t <= T_MAX; t++) {
        const expected = flat(table[t - T_MIN]);
        const found = parsed[t] || [];
        n += expected.length;
        if (found.length !== expected.length) {
            problems.push(`${path.basename(file)} ${name}(${t}): ${found.length} values, expected ${expected.length}`);
            continue;
        }
        const bad = expected.findIndex((v, i) => v !== found[i]);
        if (bad >= 0) problems.push(`${path.basename(file)} ${name}(${t}): value ${bad} differs`);
    }
    if (Object.keys(parsed).length !== T_MAX - T_MIN + 1) {
        problems.push(`${path.basename(file)} ${name}: ${Object.keys(parsed).length} branches, expected ${T_MAX - T_MIN + 1}`);
    }
    return n;
}

async function main() {
    const curve = process.argv[2];
    const check = process.argv[3] === "--check";
    if (!CURVES[curve] || (process.argv[3] && !check)) {
        console.error("Usage: node tools/poseidon_generate_constants.js <bn128|bls12381> [--check]");
        process.exit(1);
    }
    const c = CURVES[curve];
    const opt = await loadTable(c.opt);
    const ref = await loadTable(c.ref);
    checkShapes(opt, ref);

    const dir = path.join(__dirname, "..", "circuits");
    const fileOpt = path.join(dir, `poseidon_constants${c.suffix}.circom`);
    const fileOld = path.join(dir, `poseidon_constants_old${c.suffix}.circom`);
    const fn = (k) => `POSEIDON_${k}${c.fnSuffix}`;

    if (!check) {
        if (curve === "bn128") {
            console.error("The files of bn128 are the original ones of circomlib: use --check.");
            process.exit(1);
        }
        fs.writeFileSync(fileOpt,
            header(curve, "Optimized form (C, S, M, P), used by poseidon.circom.") +
            ["C", "M", "P", "S"].map((k) => formatFunction(fn(k), opt[k])).join("\n"));
        fs.writeFileSync(fileOld,
            header(curve, "Reference form (C, M), used by poseidon_old.circom.") +
            ["C", "M"].map((k) => formatFunction(fn(k), ref[k])).join("\n"));
        console.log(`written ${path.relative(process.cwd(), fileOpt)} and ${path.relative(process.cwd(), fileOld)}`);
    }

    const problems = [];
    let n = 0;
    for (const k of ["C", "S", "M", "P"]) n += compare(fileOpt, fn(k), opt[k], problems);
    for (const k of ["C", "M"]) n += compare(fileOld, fn(k), ref[k], problems);
    if (problems.length) {
        console.error(`${curve}: the circom files differ from circomlibjs\n  ` + problems.join("\n  "));
        process.exit(1);
    }
    console.log(`${curve}: ${n} constants in the two circom files are equal to the ones of circomlibjs`);
}

main().catch((e) => {
    console.error(e);
    process.exit(1);
});
