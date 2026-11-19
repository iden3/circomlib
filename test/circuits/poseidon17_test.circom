pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../circuits/poseidon.circom";

// The round constants exist for 1 to 16 inputs. 17 must be rejected at compile time.
component main = Poseidon(17);
