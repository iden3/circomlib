pragma circom 2.3.0;
pragma prime bn128, bls12381;

include "../../../circuits/binnums/eddsapedersen_old.circom";
include "../../../circuits/binnums/tags-managing.circom";

template A(n){
    signal input msg[n];

    input signal A[256];
    input signal R8[256];
    input signal S[256];
    
    // The inputs are the 256 bit encodings: the bits of the field element (nb of them:
    // 254 in bn128, 255 in bls12381), zeros up to bit 254 and the sign in bit 255.
    var nb = maxbits();
    BinaryPoint(nb) A_aux;
    BinaryPoint(nb) R8_aux;
    BinaryPoint(nb) S_aux;

    BinaryNumber(n) msg_aux <== BinaryCheckArray_bin(n)(msg);
    component check_a = BinaryCheckArray(256);
    check_a.in <== A;
    for (var i = 0; i < nb; i++){
        check_a.out[i] ==> A_aux.binY[i];
    }
    for (var i = nb; i < 255; i++){
        check_a.out[i] === 0;
    }
    check_a.out[255] ==> A_aux.signX;
    component check_R8 = BinaryCheckArray(256);
    check_R8.in <== R8;
    for (var i = 0; i < nb; i++){
        check_R8.out[i] ==> R8_aux.binY[i];
    }
    for (var i = nb; i < 255; i++){
        check_R8.out[i] === 0;
    }
    check_R8.out[255] ==> R8_aux.signX;
    component check_S = BinaryCheckArray(256);
    check_S.in <== S;
    for (var i = 0; i < nb; i++){
        check_S.out[i] ==> S_aux.binY[i];
    }
    for (var i = nb; i < 255; i++){
        check_S.out[i] === 0;
    }
    check_S.out[255] ==> S_aux.signX;

    
    EdDSAPedersenVerifier_bin(n)(msg_aux, A_aux, R8_aux, S_aux);

}

component main = A(80);

