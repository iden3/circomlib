pragma circom 2.3.0;
pragma prime generic;


bus Point(){
    signal x;
    signal y;
}


bus BinaryPoint(n) {
    signal {binary} binY[n];
    signal {binary} signX;
}



bus BinaryNumber(n){
    signal {binary} bits[n];
}

