pragma circom 2.3.0;
pragma prime bn128;

include "../../circuits/mimcsponge.circom";

component main = MiMCSponge(2, 220, 3);
