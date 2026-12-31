/*
    Copyright 2018 0KIMS association.

    This file is part of circom (Zero Knowledge Circuit Compiler).

    circom is a free software: you can redistribute it and/or modify it
    under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    circom is distributed in the hope that it will be useful, but WITHOUT
    ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
    or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public
    License for more details.

    You should have received a copy of the GNU General Public License
    along with circom. If not, see <https://www.gnu.org/licenses/>.
*/
pragma circom 2.3.0;
pragma prime bn128, bls12381;

/*
    Curves
    ======

    The circuits of this library that work on an elliptic curve, or that use constants generated
    for a field, take them from the functions of this file. The curve is not a parameter: it is
    selected by the prime that circom compiles for.

        circom -p bls12381  (the default)   Jubjub
        circom -p bn128                     Baby Jubjub

    Any other prime fails at compile time in CURVE_ID(). The templates that do not depend on the
    curve (bitify, comparators, gates, mux, sha256, ...) do not use this file and work for any prime.

    The embedded curve is the twisted Edwards curve

        a*x^2 + y^2 = 1 + d*x^2*y^2

    defined over the field of the circuit, that is, the scalar field F_r of the curve of the
    proving system. In both cases a is a square and d is not, so the addition law is complete,
    and the group has order 8*l with l prime.

    bn128: Baby Jubjub (EIP-2494)
        r = 21888242871839275222246405745257275088548364400416034343698204186575808495617
        a = 168700
        d = 168696
        l = 2736030358979909402780800718157159386076813972158567259200215660948447373041 (251 bits)

    bls12381: Jubjub
        r = 52435875175126190479447740508185965837690552500527637822603658699938581184513
        a = -1
        d = -(10240/10241)
        l = 6554484396890773809930967563523245729705921265872317281365359162392183254199 (252 bits)

    The templates keep the names of Baby Jubjub (BabyAdd, BabyCheck, BabyPbk, ...) for the two
    curves. babyjub_params.circom keeps its functions, which return the values of this file.

    These are the same parameters that circomlibjs uses for each curve.
*/


/*
*** CURVE_ID(): function that returns the identifier of the curve whose scalar field is the field of the circuit
        - Inputs: None
        - Outputs: 1 if the field is the one of bn128, 2 if it is the one of bls12381

    -1 is p - 1 in the field of the circuit, and it is compared with the value of p - 1 of each
    supported field. The compilation fails with any other prime.
*/

function CURVE_ID() {
    if (-1 == 21888242871839275222246405745257275088548364400416034343698204186575808495616) {
        return 1;
    }
    if (-1 == 52435875175126190479447740508185965837690552500527637822603658699938581184512) {
        return 2;
    }
    assert(0 == 1); // The prime is not supported: it must be the one of bn128 or of bls12381
    return 0;
}


/*
*** BABYJUB_A(), BABYJUB_D(): functions that return the parameters a and d of the curve in twisted Edwards form
                              a*x^2 + y^2 = 1 + d*x^2*y^2
*/

function BABYJUB_A() {
    if (CURVE_ID() == 1) {
        return 168700;
    }
    return -1;
}

function BABYJUB_D() {
    if (CURVE_ID() == 1) {
        return 168696;
    }
    return 19257038036680949359750312669786877991949435402254120286184196891950884077233;
}


/*
*** BABYJUB_MONT_A(), BABYJUB_MONT_B(): functions that return the parameters A and B of the curve in Montgomery form
                                        B*v^2 = u^3 + A*u^2 + u
                                        that is birationally equivalent to the twisted Edwards one:

        A = 2*(a + d)/(a - d)        B = 4/(a - d)

    They are 168698 and 1 in Baby Jubjub and 40962 and -40964 in Jubjub.
*/

function BABYJUB_MONT_A() {
    var a = BABYJUB_A();
    var d = BABYJUB_D();
    return 2*(a + d)/(a - d);
}

function BABYJUB_MONT_B() {
    var a = BABYJUB_A();
    var d = BABYJUB_D();
    return 4/(a - d);
}


/*
*** BABYJUB_SUBORDER(): function that returns l, the order of the prime subgroup of the curve.
                        The order of the curve is 8*l.
*/

function BABYJUB_SUBORDER() {
    if (CURVE_ID() == 1) {
        return 2736030358979909402780800718157159386076813972158567259200215660948447373041;
    }
    return 6554484396890773809930967563523245729705921265872317281365359162392183254199;
}


/*
*** BABYJUB_BASE8(): function that returns the point B = 8*G = [x, y] in twisted Edwards form that generates
                     the subgroup of order l. G generates the whole group.

    In Baby Jubjub
        G = (995203441582195749578291179787384436505546430278305826713579947235728471134,
             5472060717959818805561601436314318772137091100104008585924551046643952123905)
    In Jubjub G is the point of order 8*l with the smallest y, which is 11:
        G = (44746807950788659978687200207992930935149218647843500701850233404325651525118, 11)
*/

function BABYJUB_BASE8() {
    var base[2];
    if (CURVE_ID() == 1) {
        base = [
            5299619240641551281634865583518297030282874472190772894086521144482721001553,
            16950150798460657717958625567821834550301663161624707787222815936182638968203
        ];
    } else {
        base = [
            28336281903124990867587793011069573392383982287722241916350956173377953689573,
            39385640392217313770878525135509063452020585410343666726093009378539878503883
        ];
    }
    return base;
}


/*
*** PEDERSEN_BASES(): function that returns the 10 points [x, y] in twisted Edwards form that the Pedersen hash uses as bases

    BASE[s] = 8 * P, so it has order l. P is the point whose 256-bit encoding (y in the low bits,
    the sign of x in bit 255) is blake256("PedersenGenerator_<s>_<try>"), for the first <try>
    that gives a point of the curve. <s> and <try> are written with 32 decimal digits.

    In bn128, bit 254 of the hash is set to 0 before decoding it, because y has at most 254 bits
    in Baby Jubjub. In bls12381, y has 255 bits, so the whole hash is decoded.
    They are the bases that circomlibjs computes for each curve.
*/

function PEDERSEN_BASES() {
    var base[10][2];
    if (CURVE_ID() == 1) {
        base = [
            [10457101036533406547632367118273992217979173478358440826365724437999023779287,19824078218392094440610104313265183977899662750282163392862422243483260492317],
            [2671756056509184035029146175565761955751135805354291559563293617232983272177,2663205510731142763556352975002641716101654201788071096152948830924149045094],
            [5802099305472655231388284418920769829666717045250560929368476121199858275951,5980429700218124965372158798884772646841287887664001482443826541541529227896],
            [7107336197374528537877327281242680114152313102022415488494307685842428166594,2857869773864086953506483169737724679646433914307247183624878062391496185654],
            [20265828622013100949498132415626198973119240347465898028410217039057588424236,1160461593266035632937973507065134938065359936056410650153315956301179689506],
            [1487999857809287756929114517587739322941449154962237464737694709326309567994,14017256862867289575056460215526364897734808720610101650676790868051368668003],
            [14618644331049802168996997831720384953259095788558646464435263343433563860015,13115243279999696210147231297848654998887864576952244320558158620692603342236],
            [6814338563135591367010655964669793483652536871717891893032616415581401894627,13660303521961041205824633772157003587453809761793065294055279768121314853695],
            [3571615583211663069428808372184817973703476260057504149923239576077102575715,11981351099832644138306422070127357074117642951423551606012551622164230222506],
            [18597552580465440374022635246985743886550544261632147935254624835147509493269,6753322320275422086923032033899357299485124665258735666995435957890214041481]
        ];
    } else {
        base = [
            [24862875437906908962688244467797151009022882153096243825089052562651244732624,43429221115712330022905464522360599452857798602675593740050427696929441925760],
            [50526856753022108992061876587192753415171345335286881981086395437083947603009,9188083726584234383874455256672579808167107897252323456785396999164142414737],
            [44840285236415757926477220346757016685545788178182360804304036274432637677074,37580405785676837681999390004238847936138202085275951018721346404764230127204],
            [18343928947646886295111275498778014773519280963683453711047963012222388360109,19686923623015886382123232561258911134529883421419465185496090016366469459129],
            [23782613174836400550325096331585370976146113811808410108552408497131346257244,49301199945540954522793592629392691095560816400585688103009487604429960667030],
            [14551426570295937019385637310032977196176367227302423378294541511661778272052,7945797778447646521819898502417319877835857371320315318371327417204487174148],
            [14680946459785985076096057897917398996439836315345299071950902309273833365596,49321921867062491726338153136398158352480459428871368908331902084796182891918],
            [48257151619229968626205818245841146986369437341462976601859108903783272287495,47101187640697402451569707511467143252276563727210061640972883845777055863452],
            [46993657197121296029397158074322915402770767029183294456744702899036664749152,22875468864905740898871729196699083276238172698010338371110733416766840075381],
            [8311001799307331569229876120587079704145897734892718679457076459680452430070,21212786665650996605753492848265867683421493376800258089675253898738256077083]
        ];
    }
    return base;
}
