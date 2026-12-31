pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/smt/smtprocessor.circom";

component main = SMTProcessor(10);
