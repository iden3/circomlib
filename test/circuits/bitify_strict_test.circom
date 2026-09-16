pragma circom 2.3.0;
pragma prime generic;

include "../../circuits/bitify.circom";

// Num2Bits_strict and Bits2Num_strict both work on maxbits() bits and both
// run an AliasCheck, so they only accept bit patterns below the prime.

template Main(){
    signal input in;
    signal input inb[maxbits()];

    signal output bits[maxbits()] <== Num2Bits_strict()(in);
    signal output num <== Bits2Num_strict()(inb);
}

component main = Main();
