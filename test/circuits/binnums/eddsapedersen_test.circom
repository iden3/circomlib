pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/eddsapedersen.circom";
include "../../../circuits/binnums/tags-managing.circom";

template A(n){
    signal input msg[n];

    input signal A[256];
    input signal R8[256];
    input signal S[256];

    // The inputs are the 256 bit encodings: the bits of the field element (nb of them:
    // 254 in bn128, 255 in bls12381), zeros up to bit 254 and the sign in bit 255.
    // A BinaryPoint has no place for those zeros, so they are checked here.
    var nb = maxbits();
    for (var i = nb; i < 255; i++) {
        A[i] === 0;
        R8[i] === 0;
        S[i] === 0;
    }
    
    BinaryPoint(nb) A_aux;
    BinaryPoint(nb) R8_aux;
    BinaryPoint(nb) S_aux;

    BinaryNumber(n) msg_aux <== BinaryCheckArray_bin(n)(msg);
    component check_a = BinaryCheckArray(nb+1);
    for (var i = 0; i < nb; i++){
        check_a.in[i] <== A[i];
    }
    check_a.in[nb] <== A[255];
    for (var i = 0; i < nb; i++){
        A_aux.binY[i] <== check_a.out[i];
    }
    A_aux.signX <== check_a.out[nb];
    
    component check_R8 = BinaryCheckArray(nb+1);
    for (var i = 0; i < nb; i++){
        check_R8.in[i] <== R8[i];
    }
    check_R8.in[nb] <== R8[255];
    for (var i = 0; i < nb; i++){
        R8_aux.binY[i] <== check_R8.out[i];
    }
    R8_aux.signX <== check_R8.out[nb];
    
    component check_S = BinaryCheckArray(nb+1);
    for (var i = 0; i < nb; i++){
        check_S.in[i] <== S[i];
    }
    check_S.in[nb] <== S[255];
    for (var i = 0; i < nb; i++){
        S_aux.binY[i] <== check_S.out[i];
    }
    S_aux.signX <== check_S.out[nb];

    
    EdDSAPedersenVerifier_bin(n)(msg_aux, A_aux, R8_aux, S_aux);

}

component main = A(80);

