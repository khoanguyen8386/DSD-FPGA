// C9 - BCD to 7-segment decoder for the DE2-115 HEX displays (segments are ACTIVE LOW: 0 = on)
`timescale 1ns/1ps
//      inputs A B C D (A = MSB), valid codes 0 - 9 (10 - 15 are don't-cares)
//      active-high minimized equations (book Example 3.10 derives segment a):
//      a = A + C + BD + B'D'        b = B' + C'D' + CD          c = B + C' + D
//      d = A + B'D' + B'C + CD' + BC'D                          e = B'D' + CD'
//      f = A + C'D' + BC' + BD'     g = A + B'C + BC' + CD'
//      hex[0] = segment a ... hex[6] = segment g ; hex[i] = NOT(segment)
module seg7_gl (input [3:0] bcd, output [6:0] hex);
  wire A = bcd[3], B = bcd[2], C = bcd[1], D = bcd[0];
  wire An, Bn, Cn, Dn;
  wire sa, sb, sc, sd, se, sf, sg;
  wire a1, a2, b1, b2, d1, d2, d3, d4, e1, e2, f1, f2, f3, g1, g2, g3;
  not invA (An, A);
  not invB (Bn, B);
  not invC (Cn, C);
  not invD (Dn, D);

  and ga1 (a1, B, D);
  and ga2 (a2, Bn, Dn);
  or  goa (sa, A, C, a1, a2);

  and gb1 (b1, Cn, Dn);
  and gb2 (b2, C, D);
  or  gob (sb, Bn, b1, b2);

  or  goc (sc, B, Cn, D);

  and gd1 (d1, Bn, Dn);
  and gd2 (d2, Bn, C);
  and gd3 (d3, C, Dn);
  and gd4 (d4, B, Cn, D);
  or  god (sd, A, d1, d2, d3, d4);

  and ge1 (e1, Bn, Dn);
  and ge2 (e2, C, Dn);
  or  goe (se, e1, e2);

  and gf1 (f1, Cn, Dn);
  and gf2 (f2, B, Cn);
  and gf3 (f3, B, Dn);
  or  gof (sf, A, f1, f2, f3);

  and gg1 (g1, Bn, C);
  and gg2 (g2, B, Cn);
  and gg3 (g3, C, Dn);
  or  gog (sg, A, g1, g2, g3);

  not nh0 (hex[0], sa);
  not nh1 (hex[1], sb);
  not nh2 (hex[2], sc);
  not nh3 (hex[3], sd);
  not nh4 (hex[4], se);
  not nh5 (hex[5], sf);
  not nh6 (hex[6], sg);
endmodule
