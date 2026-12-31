pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/eddsa.circom";

component main = EdDSAVerifier(80);
