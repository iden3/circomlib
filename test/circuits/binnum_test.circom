pragma circom 2.3.0;
pragma prime generic;
include "../../circuits/comparators.circom";
include "../../circuits/aliascheck.circom";
include "../../circuits/binnum.circom";
include "../../circuits/tags-managing.circom";


template Main(){
    var n = maxbits(); // bits of the prime: 254 in bn128, 255 in bls12381
    input signal in;
    input signal inb[n];
    
    BinaryNumber(n)  aux1 <== Num2Bin(n)(in);
    AliasCheck()(aux1.bits);
    aux1.bits === inb;
    
    signal s <== Bin2Num(n)(aux1);
    s === in;

    BinaryNumber(n)  aux2 <== Num2BinNeg(n)(in);
    AliasCheck()(aux2.bits);

    signal iz <== IsZero()(in);
    signal ns <== Bin2Num(n)(aux2);
    ns + iz * 2**n === 2**n - in;
}

component main = Main();
