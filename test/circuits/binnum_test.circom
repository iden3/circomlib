pragma circom 2.3.0;
pragma prime generic;
include "../../circuits/comparators.circom";
include "../../circuits/aliascheck.circom";
include "../../circuits/binnum.circom";
include "../../circuits/tags-managing.circom";


template Main(){
    var n = maxbits(); // bits of the prime: 254 in bn128, 255 in bls12381
    var nNeg = maxbits() - 1; // the widest Num2BinNeg: 253 in bn128, 254 in bls12381
    input signal in;
    input signal inb[n];
    input signal inneg;
    
    BinaryNumber(n)  aux1 <== Num2Bin(n)(in);
    AliasCheck()(aux1.bits);
    aux1.bits === inb;
    
    signal s <== Bin2Num(n)(aux1);
    s === in;

    // Num2BinNeg needs n < maxbits(), so its widest instance is maxbits() - 1, where 2**nNeg is
    // an integer below the prime and the constraint below means what it says.
    BinaryNumber(nNeg)  aux2 <== Num2BinNeg(nNeg)(inneg);

    signal iz <== IsZero()(inneg);
    signal ns <== Bin2Num(nNeg)(aux2);
    ns + iz * 2**nNeg === 2**nNeg - inneg;
}

component main = Main();
