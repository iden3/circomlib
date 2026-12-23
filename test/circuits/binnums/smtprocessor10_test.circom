pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/smt/smtprocessor.circom";
include "../../../circuits/binnums/tags-managing.circom";


template Main() {
    input signal oldRoot;
    input signal siblings[10];
    input signal oldKey;
    input signal oldValue;
    input signal isOld0;
    input signal newKey;
    input signal newValue;
    input signal fnc[2];
    
    output signal newRoot;

    newRoot <== SMTProcessor_bin(10)(oldRoot, siblings, oldKey, oldValue, BinaryCheck()(isOld0), newKey, newValue, BinaryCheckArray_bin(2)(fnc));

    
}

component main = Main();
