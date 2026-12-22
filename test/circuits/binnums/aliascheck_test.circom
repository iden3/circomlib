pragma circom 2.3.0;
pragma prime generic;
include "../../../circuits/binnums/aliascheck.circom";
include "../../../circuits/binnums/tags-managing.circom";


template Main(){
    var n = maxbits(); // bits of the prime: 254 in bn128, 255 in bls12381
    input signal in[n];
    
    component ac = AliasCheck_bin();
    ac.in <== BinaryCheckArray_bin(n)(in);


}

component main = Main();
