pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/poseidon.circom";

component main = PoseidonEx(16, 17);