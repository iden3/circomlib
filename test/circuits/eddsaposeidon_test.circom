pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/eddsaposeidon.circom";

component main = EdDSAPoseidonVerifier();
