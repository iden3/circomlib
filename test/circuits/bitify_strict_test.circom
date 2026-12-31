pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";
include "../../circuits/tags-managing.circom";

// Num2Bits_strict and Bits2Num_strict both work on maxbits() bits and both
// run an AliasCheck, so they only accept bit patterns below the prime.

template Main(){
    var n = maxbits(); // bits of the prime: 254 in bn128, 255 in bls12381
    input signal in;
    input signal inb[n];

    output signal {binary} bits[n] <== Num2Bits_strict()(in);
    output signal {maxbit} num <== Bits2Num_strict()(BinaryCheckArray(n)(inb));

    assert(num.maxbit == maxbits());
}

component main = Main();
