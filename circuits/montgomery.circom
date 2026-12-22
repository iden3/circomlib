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
 
include "buses.circom";
include "comparators.circom";
include "curves.circom";
 
// The templates and functions of this file work for the prime fields of bn128 and of bls12381.
// The curve is Baby Jubjub in the first one and Jubjub in the second one: see curves.circom.

/*
    Source: https://en.wikipedia.org/wiki/Montgomery_curve

*/

/*
    The Baby-Jubjub Montgomery elliptic curve defined over the finite field bn128 is given by the equation

    B*v^2 = u^3 + A*u^2 + u, A = 168698, B = 1

    This curve is birationally equivalent to the twisted Edwards elliptic curve

    a*x^2 + y^2 = 1 + d*x^2*y^2, a = 168700 = (A+2)/B, d = 168696 = (A-2)/B

                                    u     u-1                                     1+y       1+y
    via the map (u,v) -> (x,y) = [ --- , ----- ] with inverse (x,y) -> (u,v) = [ ----- , --------- ]
                                    v     u+1                                     1-y     (1-y)*x

    Since a is a square in bn128, the twisted Edwards curve is isomorphic to the Edwards curve
    
    x'^2 + y'^2 = 1 + d'*x'^2*y'^2

    via the map (x,y) -> (x',y') = [ sqrt(a)*x , y ]

    where d' = 9706598848417545097372247223557719406784115219466060233080913168975159366771.
    Here circuits are provided to transform a point of the Baby-Jubjub curve in twisted Edwards to its Montgomery form and vice versa.
    Circuits to add and double points of the Baby-Jubjub Montgomery curve are provided as well.

    Group structure (Baby Jubjub):

        curve order  n = 8 * l
        cofactor     h = 8
        subgroup     l = 2736030358979909402780800718157159386076813972158567259200215660948447373041
                         (251-bit prime)

    Jubjub (when the circuit is compiled for bls12381):

        The twisted Edwards curve has a = -1 and d = -(10240/10241), and the same two maps relate it to
        the Montgomery curve B*v^2 = u^3 + A*u^2 + u with

            A = 2*(a + d)/(a - d) = 40962        B = 4/(a - d) = -40964

        B is not 1 as in Baby Jubjub, so the templates of this file use the formulas with B.
        The group has order 8 * l with l = 6554484396890773809930967563523245729705921265872317281365359162392183254199
        (252-bit prime).

    In both curves a is a square and d is not. This is what makes the maps well defined on the
    points of order l: u = -1 would need B*v^2 = A - 2 = B*d, and v = 0 would need u = 0 (the point
    of order 2) or u^2 + A*u + 1 = 0, whose discriminant A^2 - 4 = B^2*a*d is not a square.
*/

/*
    Montgomery addition and doubling are cheaper than the Edwards ones in
    babyjub.circom (3-4 constraints instead of 6), but they are NOT complete:
    the identity cannot be represented, and the formulas fail for P1 = +-P2.
    Callers must rule these cases out.

    Edwards points are (x, y) and Montgomery points are (u, v).

    spec tag babyedwards: a*(p.x)^2 + (p.y)^2 = 1 + d*(p.x)^2*(p.y)^2
    spec tag babymontgomery: B*(p.y)^2 = (p.x)^3 + A*(p.x)^2 + p.x

    with the a, d, A and B of the curve (168700, 168696, 168698 and 1 in Baby Jubjub).
*/

/*
*** Edwards2Montgomery(): template that receives a point of the Baby-Jubjub curve in twisted Edwards form
                          and returns the equivalent point in Montgomery form.
                          Undefined for x = 0 or y = 1, which includes the identity (0, 1).
        - Inputs: pin -> bus representing a point of the Baby-Jubjub curve in twisted Edwards form
        - Outputs: pout -> bus representing a point of the Baby-Jubjub curve in Montgomery form
         
    Map from twisted Edwards elliptic curve to its birationally equivalent Montgomery curve:
    
                          1 + y        1 + y
    (x, y) -> (u, v) = [ -------  , ----------- ]
                          1 - y      (1 - y)*x
    
*/

/* Montgomery Point tags:
  babymontgomery: it indicates that it is a point in the babyjub curve in Montgomery from;
  base: provides an identifier for the Edwards point it originates by scalar multiplication. The point P is of the form K*P_base for some K. If two Points have the same base they are both obtained by scalar multiplication from the same point;
  min_scalar: (only make sense for point with the babymontgomery and base tags). The point P is K*P_base for some K >= min_scalar;
  max_scalar: (only make sense for point with the babymontgomery and base tags). The point P is K*P_base for some K <= max_scalar;
  
*/

template Edwards2Montgomery(Id) {
    input Point {insubgroupl, babyedwards} pin;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout;

    pout.base = Id;
    pout.min_scalar = 1;
    pout.max_scalar = 1;
    
    pout.x <-- (1 + pin.y) / (1 - pin.y);
    pout.y <-- pout.x / pin.x;

    pout.x * (1 - pin.y) === (1 + pin.y);
    pout.y * pin.x === pout.x;
}

/*
*** Edwards2MontgomeryStrict(): template that receives a point of the Baby-Jubjub curve in twisted Edwards form
                          and returns the equivalent point in Montgomery form.
        - Inputs: pin -> bus representing a point of the Baby-Jubjub curve in twisted Edwards form
        - Outputs: pout -> bus representing a point of the Baby-Jubjub curve in Montgomery form
         
    Map from twisted Edwards elliptic curve to its birationally equivalent Montgomery curve:
    
                          1 + y        1 + y
    (x, y) -> (u, v) = [ -------  , ----------- ]
                          1 - y      (1 - y)*x
    

template Edwards2MontgomeryStrict(Id) {
    input Point {babyedwards} pin;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout;

    pout.x <-- pin.y != -1 ? (1 + pin.y) / (1 - pin.y) : 0;
    pout.y <-- pin.x != 0 ? pout.x / pin.x : 0;

    pout.x * (1 - pin.y) === (1 + pin.y);
    pout.y * pin.x === pout.x;
    signal iszx <== IsZero()(pin.x);
    iszx * pout.y === 0; // this ensures that for point (0,-1) the result is (0,0)
    pout.base = Id;
    pout.min_scalar = 1;
    pout.max_scalar = 1;
}
*/

/*
*** Montgomery2Edwards(): template that receives an input pin representing a point of the Baby-Jubjub curve in Montgomery form
                          and returns the equivalent point in twisted Edwards form.
                          Undefined for v = 0 or u = -1.
        - Inputs: pin -> bus representing a point of the Baby-Jubjub curve in Montgomery form
        - Outputs: pout -> bus representing a point of the curve Baby-Jubjub in twisted Edwards form
         
    Map from Montgomery elliptic curve to its birationally equivalent twisted Edwards curve:
    
                          u    u - 1
    (u, v) -> (x, y) = [ ---, ------- ]
                          v    u + 1

 */

template Montgomery2Edwards() {
    input Point {base, min_scalar, max_scalar, babymontgomery} pin;
    output Point {insubgroupl, babyedwards} pout;

    var l = BABYJUB_SUBORDER();
    assert(pin.max_scalar < l); 
    
    pout.x <-- pin.x / pin.y;
    pout.y <-- (pin.x - 1) / (pin.x + 1);

    pout.x * pin.y === pin.x;
    pout.y * (pin.x + 1) === pin.x - 1;

}

/*
*** Montgomery2EdwardsStrict(): template that receives an input pin representing a point of the Baby-Jubjub curve in Montgomery form
                          and returns the equivalent point in twisted Edwards form.
        - Inputs: pin -> bus representing a point of the Baby-Jubjub curve in Montgomery form
        - Outputs: pout -> bus representing a point of the curve Baby-Jubjub in twisted Edwards form
         
    Map from Montgomery elliptic curve to its birationally equivalent twisted Edwards curve:
    
                          u    u - 1
    (u, v) -> (x, y) = [ ---, ------- ]
                          v    u + 1


template Montgomery2EdwardsStrict() {
    input Point {babymontgomery} pin; // base, min_scalar, max_scalar,
    output Point {babyedwards} pout;

    pout.x <-- pin.y != 0 ? pin.x / pin.y : 0;
    pout.y <-- (pin.x - 1) / (pin.x + 1);

    pout.x * pin.y === pin.x;
    pout.y * (pin.x + 1) === pin.x - 1;
    signal iszx <== IsZero()(pin.x);
    iszx * pout.x === 0; // this ensures that for point (0,0) the result is (0,-1)
}

*/


/*
*** MontgomeryAdd(): template that receives two inputs pin1, pin2 representing points of the Baby-Jubjub curve in Montgomery form
                     and returns the addition of the points.
        - Inputs: pin1 -> bus representing a point of the Baby-Jubjub curve in Montgomery form
                  pin2 -> bus representing a point of the Baby-Jubjub curve in Montgomery form
                  Requires u1 != u2, i.e. pin1 != +-pin2. If pin1 = pin2, the lamda constraint
                  becomes 0 === 0 and the output is unconstrained.
        - Outputs: pout -> bus representing the point pin1 + pin2 of the Baby-Jubjub curve in Montgomery form
         
    Montgomery Addition Law:

                                            y2 - y1                        y2 - y1                           y2 - y1
    [x3, y3] = [x1, y1] + [x2, y2] = [ B*( --------- )^2 - A - x1 - x2, ( --------- )*(A + 2*x1 + x2) - B*( --------- )^3 - y1 ]
                                            x2 - x1                        x2 - x1                           x2 - x1

             y2 - y1
    lamda = ---------
             x2 - x1

    x3 = B*lamda^2 - A - x1 -x2

    y3 = lamda*( x1 - x3 ) - y1
*/

// It is not checked with constraints for efficiency reasons but:
// it is assumed that pin1 != (0,1) and pin2 != (0,1) and pin1 != pin2
// Otherwise the constrains are not correct
template MontgomeryAdd() {
    input Point {base, min_scalar, max_scalar, babymontgomery} pin1, pin2;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout;

    //assert(pin1.x != 0 || pin1.y != 1); 
    //assert(pin2.x != 0 || pin2.y != 1); 
    //assert(pin1.x != pin2.x || pin1.y != pin2.y );
    assert(pin1.base == pin2.base);
    assert(pin1.max_scalar < pin2.min_scalar || pin2.max_scalar < pin1.min_scalar);
    // This ensures they are different points
    
    var A = BABYJUB_MONT_A();
    var B = BABYJUB_MONT_B();

    signal lamda;

    lamda <-- (pin2.y - pin1.y) / (pin2.x - pin1.x);
    lamda * (pin2.x - pin1.x) === pin2.y - pin1.y;

    pout.x <== B*lamda*lamda - A - pin1.x - pin2.x;
    pout.y <== lamda * (pin1.x - pout.x) - pin1.y;
    pout.base = pin1.base;
    pout.min_scalar = pin1.min_scalar + pin2.min_scalar;
    pout.max_scalar = pin1.max_scalar + pin2.max_scalar;
    
    var l = BABYJUB_SUBORDER();
    assert(pout.max_scalar < l);

}

/*
*** MontgomeryDouble(): template that receives an input pin representing a point of the Baby-Jubjub curve in Montgomery form
                        and returns the point 2 * pin.
        - Inputs: pin -> bus representing a point of the Baby-Jubjub curve in Montgomery form
                      Requires pin.x != 0 (pin is not a point of order 2)
        - Outputs: pout -> bus representing the point 2*pin of the Baby-Jubjub curve in Montgomery form
         
         
    Montgomery Doubling Law:

                                   3*x1^2 + 2*A*x1 + 1                        3*x1^2 + 2*A*x1 + 1                           3*x1^2 + 2*A*x1 + 1
    [x2, y2] = 2*[x1, y1] = [ B*( --------------------- )^2 - A - x1 - x2, ( --------------------- )*(A + 2*x1 + x2) - B*( --------------------- )^3 - y1 ]
                                         2*B*y1                                     2*B*y1                                        2*B*y1

    x1_2 = x1*x1

             3*x1_2 + 2*A*x1 + 1
    lamda = ---------------------
                   2*B*y1

    x2 = B*lamda^2 - A - x1 -x1

    y2 = lamda*( x1 - x2 ) - y1

 */
 
// It is not checked for efficiency reasons but:
// it is assumed that pin != (0,1)
// Otherwise the constrains are not correct
template MontgomeryDouble() {
    input Point {base, min_scalar, max_scalar, babymontgomery} pin;
    output Point {base, min_scalar, max_scalar, babymontgomery} pout;

    assert(pin.max_scalar <= 2**249); // 2 * 2**249 < l in both curves
    //assert(pin.x != 0 || pin.y != 1);
    
    var A = BABYJUB_MONT_A();
    var B = BABYJUB_MONT_B();

    signal lamda;
    signal x1_2;

    x1_2 <== pin.x * pin.x;

    lamda <-- (3*x1_2 + 2*A*pin.x + 1) / (2*B*pin.y);
    lamda * (2*B*pin.y) === (3*x1_2 + 2*A*pin.x + 1);

    pout.x <== B*lamda*lamda - A - 2*pin.x;
    pout.y <== lamda * (pin.x - pout.x) - pin.y;
    pout.base = pin.base;
    pout.min_scalar = pin.min_scalar * 2;
    pout.max_scalar = pin.max_scalar * 2;

}



/*
*** MontgomeryBabyCheck(): template that receives an input point pin and checks that it
                           belongs to the Baby-Jubjub curve in Montgomery form.
        - Inputs: pin -> bus representing the point that we want to check
        - Outputs: pout -> the same point as the input, with the babymontgomery tag
                           attached to point out it is on the Baby-Jubjub Montgomery curve

    The set of solutions of MontgomeryBabyCheck()(p) are the points of the Baby-Jubjub
    curve in Montgomery form. They must fulfil the equation B*y^2 = x^3 + A*x^2 + x,
    with the A and B of the curve (A = 168698 and B = 1 in Baby Jubjub).

    This is the Montgomery counterpart of BabyCheck() in babyjub.circom, which does the
    same for the twisted Edwards form and grants the babyedwards tag instead.
*/

template MontgomeryBabyCheck(){
    input Point pin;
    output Point {babymontgomery} pout;
    
    var A = BABYJUB_MONT_A();
    var B = BABYJUB_MONT_B();
    
    signal x_2 <== pin.x * pin.x;
    signal y_2 <== pin.y * pin.y;
    
    B * y_2 === x_2 * pin.x + A * x_2 + pin.x; 
    
    pin ==> pout;

}
