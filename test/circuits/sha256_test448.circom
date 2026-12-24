pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/sha256/sha256.circom";

component main = Sha256(448);
