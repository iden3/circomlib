pragma circom 2.3.0;
pragma prime generic;
include "../../circuits/aliascheck.circom";
include "../../circuits/tags-managing.circom";


template Main(){
    var n = maxbits(); // bits of the prime: 254 in bn128, 255 in bls12381
    input signal in[n];
    
    component ac = AliasCheck();
    ac.in <== BinaryCheckArray(n)(in);


}

component main = Main();
