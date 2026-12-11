export
    geocentric_pluto,
    heliocentric_pluto

_tb = Array[
    [0, 0,  1, -19799805, 19850055, -5452852, -14974862,  66865439, 68951812],
    [0, 0,  2,    897144, -4954829,  3527812,   1672790, -11827535,  -332538],
    [0, 0,  3,    611149,  1211027, -1050748,    327647,   1593179, -1438890],
    [0, 0,  4,   -341243,  -189585,   178690,   -292153,    -18444,   483220],
    [0, 0,  5,    129287,   -34992,    18650,    100340,    -65977,   -85431],
    [0, 0,  6,    -38164,    30893,   -30697,    -25823,     31174,    -6032],
    [0, 1, -1,     20442,    -9987,     4878,     11248,     -5794,    22161],
    [0, 1,  0,     -4063,    -5071,      226,       -64,      4601,     4032],
    [0, 1,  1,     -6016,    -3336,     2030,      -836,     -1729,      234],
    [0, 1,  2,     -3956,     3039,       69,      -604,      -415,      702],
    [0, 1,  3,      -667,     3572,     -247,      -567,       239,      723],
    [0, 2, -2,      1276,      501,      -57,        1,        67,      -67],
    [0, 2, -1,      1152,     -917,     -122,       175,      1034,     -451],
    [0, 2,  0,       630,    -1277,      -49,      -164,      -129,      504],
    [1, -1, 0,      2571,     -459,     -197,       199,       480,     -231],
    [1, -1, 1,       899,    -1449,      -25,       217,        2,     -441],
    [1, 0, -3,     -1016,     1043,      589,      -248,     -3359,      265],
    [1, 0, -2,     -2343,    -1012,     -269,       711,      7856,    -7832],
    [1, 0, -1,      7042,      788,      185,       193,        36,    45763],
    [1, 0,  0,      1199,     -338,      315,       807,      8663,     8547],
    [1, 0,  1,       418,      -67,     -130,       -43,      -809,     -769],
    [1, 0,  2,       120,     -274,        5,        3,       263,     -144],
    [1, 0,  3,       -60,     -159,        2,        17,      -126,       32],
    [1, 0,  4,       -82,      -29,        2,        5,       -35,      -16],
    [1, 1, -3,       -36,      -29,        2,        3,       -19,       -4],
    [1, 1, -2,       -40,        7,        3,        1,       -15,        8],
    [1, 1, -1,       -14,       22,        2,        -1,        -4,       12],
    [1, 1,  0,        4,       13,        1,        -1,        5,        6],
    [1, 1,  1,        5,        2,        0,        -1,        3,        1],
    [1, 1,  3,        -1,        0,        0,        0,        6,       -2],
    [2, 0, -6,        2,        0,        0,        -2,        2,        2],
    [2, 0, -5,        -4,        5,        2,        2,        -2,       -2],
    [2, 0, -4,        4,       -7,       -7,        0,        14,       13],
    [2, 0, -3,        14,       24,       10,        -8,       -63,       13],
    [2, 0, -2,       -49,      -34,       -3,        20,       136,     -236],
    [2, 0, -1,       163,      -48,        6,        5,       273,     1065],
    [2, 0,  0,        9,      -24,       14,        17,       251,      149],
    [2, 0,  1,        -4,        1,       -2,        0,       -25,       -9],
    [2, 0,  2,        -3,        1,        0,        0,        9,       -2],
    [2, 0,  3,        1,        3,        0,        0,        -8,        7],
    [3, 0, -2,        -3,       -1,        0,        1,        2,      -10],
    [3, 0, -1,        5,       -3,        0,        0,        19,       35],
    [3, 0,  0,        0,        0,        1,        0,        10,        3] ]

"""
    heliocentric_pluto(jd)

Compute heliocentric coordinates of Pluto.

Meeus - chapter 37

will return meaningless results if called for a date before 1885 or after 2099

Input: jd in dynamic time

Returns : heliocentric longitude and latitude (relative  to J2000.0 equinox)
          heliocentric radius in AU

"""
function heliocentric_pluto(jd)
    T = jd_to_jcent(jd)
    J = deg2rad(34.35 + 3034.9057 * T) # Mean longitude of Jupiter
    S = deg2rad(50.08 + 1222.1138 * T) # Mean longitude of Saturn
    P = deg2rad(238.96 + 144.9600 * T) # Mean longitude of Pluto

    (l, b, r) = 0, 0 , 0

    for (i, j, k, Al, Bl, Ab, Bb, Ar, Br) in _tb
        alpha = i * J + j * S + k * P
        s = sin(alpha)
        c = cos(alpha)
        l = l + Al * s + Bl * c
        b = b + Ab * s + Bb * c
        r = r + Ar * s + Br * c
    end
    l = l * 1e-6 + 238.958116 + 144.96 * T
    b = b * 1e-6 - 3.908239
    r = r * 1e-7 + 40.7241346
    return (l, b, r)
end

"""
    geocentric_pluto(jd)

Compute geocentric coordinates of Pluto.

Return x, y, z
"""
function geocentric_pluto(jd)
    (l, b, r) = heliocentric_pluto(jd)
    l = deg2rad(l)
    b = deg2rad(b)
    x = r * cos(l) * cos(b)
    # cos e = 0.917482062
    # sin e = 0.397777156
    # e is the mean obliquity of the ecliptic at J2000.0
    y = r * (sin(l) * cos(b) * 0.917482062 - sin(b) * 0.397777156)
    z = r * (sin(l) * cos(b) * 0.397777156 + sin(b) * 0.917482062)
    return (x, y, z)
end

# Find heliocentric ecliptic (J2000) position from `heliocentric_pluto`
# Precess it to the mean ecliptic of date (Meeus, Astronomical Algorithms, 21.5-21.7).
# Subtract the Earth's VSOP87D position, iterate for light-time, add nutation.

"""
    precess_ecliptic_j2000(jd, l, b)

radians in, radians out
"""
function precess_ecliptic_j2000(jd, l, b)
    T = jd_to_jcent(jd)
    eta = deg2rad((47.0029 * T - 0.03302 * T^2 + 0.00006 * T^3) / 3600)
    Pi = deg2rad(174.876384 - 869.8089 * T / 3600 + 0.03536 * T^2 / 3600)
    p = deg2rad((5029.0966 * T + 1.11113 * T^2 - 0.000006 * T^3) / 3600)
    A = cos(eta) * cos(b) * sin(Pi - l) - sin(eta) * sin(b)
    B = cos(b) * cos(Pi - l)
    C = cos(eta) * sin(b) + sin(eta) * cos(b) * sin(Pi - l)
    return (mod2pi(p + Pi - atan(A, B)), asin(C))
end

"""
    apparent_pluto(jd, dpsi, eps; delta = days_per_second)

Find apparent position of Pluto.
"""
function apparent_pluto(jd, dpsi, eps; delta = days_per_second)
    tau = 0.0
    # light-time, days
    l = b = 0.0
    for _ in 1:30
        t = jd - tau
        L0, B0, R0 = vsop87d_dimension(t, "Earth")
        # degrees, degrees, AU (J2000 ecliptic)
        lp, bp, rp = heliocentric_pluto(t) 
        lp, bp = precess_ecliptic_j2000(jd, deg2rad(lp), deg2rad(bp))
        x = rp * cos(bp) * cos(lp) - R0 * cos(B0) * cos(L0)
        y = rp * cos(bp) * sin(lp) - R0 * cos(B0) * sin(L0)
        z = rp * sin(bp) - R0 * sin(B0)
        l = atan(y, x)
        b = atan(z, hypot(x, y))
        tau_new = 0.0057755183 * sqrt(x^2 + y^2 + z^2)
        abs(tau_new - tau) < delta && break
        tau = tau_new
    end
    return ecl_to_equ(mod2pi(l + dpsi), b, eps)
end
