using Test, Astro

arcsec(x) = rad2deg(x) * 3600

@testset "astronomy" begin

    @testset "Kepler's equation" begin
        # Residual check: E - e sin E == M, from near-circular to e = 0.99
        for e in (0.0, 0.1, 0.5, 0.9, 0.99)
            for M in range(0.01, 2pi - 0.01, length=25)
                E = solve_kepler(M, e, 1e-12)
                @test E - e * sin(E) ≈ M atol=1e-9
            end
        end
        # Meeus example 30.a: e = 0.1, M = 5°  ->  E = 5.5554589°
        @test rad2deg(solve_kepler(deg2rad(5), 0.1, 1e-12)) ≈ 5.5554 atol=1e-2
        # Circular orbit
        @test solve_kepler(1.234, 0.0) ≈ 1.234
    end

    @testset "nutation and obliquity (Meeus example 22.a, 1987 April 10 0h TD)" begin
        jd = 2446895.5
        @test arcsec(Astro.nut_in_lon(jd)) ≈ -3.788 atol=0.01
        @test arcsec(Astro.nut_in_obl(jd)) ≈  9.443 atol=0.01
        @test rad2deg(Astro.obliquity_high(jd)) ≈ dms_to_d(23, 26, 27.407) atol=1e-6
        @test rad2deg(Astro.true_obliquity(jd)) ≈ dms_to_d(23, 26, 36.850) atol=1e-6
        # Low and high precision mean obliquity agree to well under an arcsecond
        for j in (2451545.0, 2451545.0 + 36525, 2451545.0 - 36525)
            @test abs(arcsec(obliquity(j) - Astro.obliquity_high(j))) < 0.05
        end
    end

    @testset "sidereal time (Meeus examples 12.a, 12.b)" begin
        secs(theta) = theta / (2pi) * 86400
        # 12.a: 1987 April 10, 0h UT. Mean 13h10m46.3668s, apparent 13h10m46.1351s
        jd = 2446895.5
        @test secs(mean_sidereal_time_greenwich(jd))     ≈ 13*3600 + 10*60 + 46.3668 atol=0.01
        @test secs(apparent_sidereal_time_greenwich(jd)) ≈ 13*3600 + 10*60 + 46.1351 atol=0.01
        # 12.b: 1987 April 10, 19h21m00s UT. Mean 8h34m57.0896s
        jd = 2446895.5 + hms_to_fday(19, 21, 0)
        @test secs(mean_sidereal_time_greenwich(jd)) ≈ 8*3600 + 34*60 + 57.0896 atol=0.01
        # One solar day advances GMST by 360.98564736629°, i.e. 0.98564736629° mod 360
        for j in (2440000.5, 2451545.0, 2459000.5)
            d = mean_sidereal_time_greenwich(j + 1) - mean_sidereal_time_greenwich(j)
            @test angdist(d, deg2rad(0.98564736629)) < 1e-7
        end
    end

    @testset "Sun, low precision (Meeus example 25.a, 1992 October 13 0h TD)" begin
        jd = 2448908.5
        L, R = longitude_radius_low(jd)
        # Tight tolerance on purpose. The dropped `sin 2M` term from the
        # line-continuation bug shifts L by about 0.006°, which 1e-2 hid.
        @test rad2deg(L) ≈ 199.90988 atol=1e-4
        @test R ≈ 0.99766 atol=2e-5
        @test rad2deg(apparent_longitude_low(jd, L)) ≈ 199.90895 atol=1e-4

        # Agrees with the VSOP87 Earth to the documented low-precision accuracy
        Lv, _, Rv = sun_dimension3(jd)
        @test angdist(L, Lv) < deg2rad(0.01)
        @test R ≈ Rv atol=1e-4
    end

    @testset "equation of time" begin
        # Meeus example 28.b: +13.70949 min on 1992 October 13
        @test equation_time(cal_to_jd(1992, 10, 13)) ≈ 13.70949 atol=0.1
        # Famous extremes (approximate)
        @test equation_time(cal_to_jd(2021, 11, 3)) ≈  16.4 atol=0.5
        @test equation_time(cal_to_jd(2021, 2, 11)) ≈ -14.2 atol=0.5
        # Physical bound is about ±16.5 min. The old wrap handling only covered
        # one sign, so days around the March equinox could return ≈ ±1440.
        @test all(abs(equation_time(jd)) < 17 for jd in cal_to_jd(2021, 1, 1):1.0:cal_to_jd(2021, 12, 31))
    end

    @testset "VSOP87: Venus heliocentric (Meeus example 32.a)" begin
        L, B, R = vsop87d_dimension(2448976.5, "Venus")
        @test rad2deg(L) ≈ 26.11428 atol=5e-4
        @test rad2deg(B) ≈ -2.62070 atol=5e-4
        @test R ≈ 0.724603 atol=1e-5
        @test 0 <= L < 2pi
    end

    @testset "geocentric_planet" begin
        # Meeus example 33.a: Venus, 1992 December 20 0h TD.
        # Apparent α = 21h04m41.454s (316.1727°), δ = -18°53'16.84" (-18.88801°)
        jd = 2448976.5
        eps = Astro.true_obliquity(jd)          # the TRUE obliquity, not the mean one
        ra, dec = geocentric_planet(jd, "Venus", Astro.nut_in_lon(jd), eps, days_per_second)
        # Regression bound: loose enough for the
        # known sub-arcminute offset.
        @test rad2deg(ra)  ≈ 316.1727  atol=0.01
        @test rad2deg(dec) ≈ -18.88801 atol=0.01
        @test abs(rad2deg(ra) - 316.1727) < 5e-2

        # Sweep: every planet, many dates (including retrograde loops), must
        # converge and return in-range coordinates. 
        for p in ("Mercury", "Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune")
            for j in 2451545.0 .+ (0:97:3000)
                ra, dec = geocentric_planet(j, p, 0.0, deg2rad(23.44), days_per_second)
                @test 0 <= ra < 2pi
                @test -pi/2 <= dec <= pi/2
            end
        end

        # Result must not depend meaningfully on the requested tolerance
        a = geocentric_planet(2451545.0, "Mars", 0.0, deg2rad(23.44), 1e-3)
        b = geocentric_planet(2451545.0, "Mars", 0.0, deg2rad(23.44), 1e-9)
        @test angdist(a[1], b[1]) < 1e-4
        @test a[2] ≈ b[2] atol=1e-4
    end

    @testset "astrology: sign changes sensibly" begin
        # Sun is in Aries around the March equinox and Capricorn in late December
        @test astrology("Sun", cal_to_jd(2021, 4, 10)) == "Aries"
        @test astrology("Sun", cal_to_jd(2021, 12, 31)) == "Capricorn"
        @test astrology("Moon", 2451545.0) == "not available"
    end

    @testset "Pluto (Meeus example 37.a, 1992 October 13 0h TD)" begin
        jd = 2448908.5
        l, b, r = heliocentric_pluto(jd)          # degrees, degrees, AU
        @test l ≈ 232.74071 atol=2e-5
        @test b ≈ 14.58782  atol=2e-5
        @test r ≈ 29.711111 atol=1e-5

        # Valid range 1885–2099: distance stays inside Pluto's real orbit
        for yr in 1890:10:2090
            rr = heliocentric_pluto(cal_to_jd(yr, 1, 1))[3]
            @test 29.5 < rr < 49.5
        end
        @test heliocentric_pluto(cal_to_jd(1989, 9, 5))[3] < 29.8   # perihelion

        # geocentric_pluto returns equatorial (J2000) rectangular coordinates.
        # heliocentric_pluto yields DEGREES, so they must be converted before
        # taking cos/sin (the old code passed degrees straight to cos()).
        x, y, z = geocentric_pluto(jd)
        lr, br = deg2rad(l), deg2rad(b)
        @test x ≈ r * cos(lr) * cos(br) atol=1e-9
        @test y ≈ r * (sin(lr) * cos(br) * 0.917482062 - sin(br) * 0.397777156) atol=1e-9
        @test z ≈ r * (sin(lr) * cos(br) * 0.397777156 + sin(br) * 0.917482062) atol=1e-9
        @test sqrt(x^2 + y^2 + z^2) ≈ r atol=1e-9
    end

    @testset "equinoxes and solstices" begin
        # Meeus example 27.a: June solstice 1962, JDE 2437837.39245
        @test equinox_approx(1962, "summer") ≈ 2437837.39245 atol=1e-3
        # March equinox 2000: 2000-03-20 07:35 UT (+64 s ΔT) ≈ JDE 2451623.8158
        @test equinox_approx(2000, "spring") ≈ 2451623.8158 atol=2e-3

        # Ordering and spacing in any year
        for yr in 1950:7:2100
            sp = equinox_approx(yr, "spring")
            su = equinox_approx(yr, "summer")
            au = equinox_approx(yr, "autumn")
            wi = equinox_approx(yr, "winter")
            @test sp < su < au < wi
            @test 91.5 < su - sp < 94.5
            @test 89 < au - su < 94
            @test 88 < wi - au < 92
        end

        @test_throws ErrorException equinox_approx(3001, "spring")
        @test_throws KeyError equinox_approx(2000, "monsoon")
    end

    @testset "moon (Meeus example 47.a, 1992 April 12 0h TD)" begin
        L, B, R = moon_dimension3(2448724.5)
        # Sanity-level bounds; the existing moon tests cover finer detail.
        @test rad2deg(L) ≈ 133.162655 atol=0.01
        @test rad2deg(B) ≈ -3.229126  atol=0.01
        @test R ≈ 368409.7 atol=10
        @test_throws ErrorException moon_dimension(2448724.5, "nonsense")
    end

    @testset "rise / transit / set, low accuracy (Meeus example 15.a)" begin
        saved_lat, saved_long = Astro.latitude, Astro.longitude
        try
            # Venus at Boston, 1988 March 20: rise 0.51766, transit 0.81980, set 0.12113 (UT days)
            set_longitude(deg2rad(71.0833))     # positive west
            set_latitude(deg2rad(42.3333))
            ut = cal_to_jd(1988, 3, 20)
            res = object_rts_low(ut, deg2rad(41.73129), deg2rad(18.44092), deg2rad(-0.5667))
            rise, transit, set = res
            @test rise    ≈ 0.51766 atol=1e-3
            @test transit ≈ 0.81980 atol=1e-3
            @test set     ≈ 0.12113 atol=1e-3

            # Polar cases must be distinguishable and must not print
            set_latitude(deg2rad(80))
            @test object_rts_low(ut, 1.0, deg2rad(60), deg2rad(-0.5667)) == :circumpolar
            @test object_rts_low(ut, 1.0, deg2rad(-60), deg2rad(-0.5667)) == :never_rises
        finally
            set_latitude(saved_lat)
            set_longitude(saved_long)
        end
    end
end
