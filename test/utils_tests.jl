using Test, Astro

# Signed, wrapped angular distance between a and b (radians), for comparisons
# that must not care whether an angle is written as 0 or 2π.
angdist(a, b) = abs(rem2pi(a - b, RoundNearest))

@testset "utils" begin

    @testset "diff_angle: b - a wrapped into (-π, π]" begin
        # NOTE: the old implementation returned 0..2π and the old tests pinned
        # that (350° instead of -10°). These follow the documented contract.
        @test diff_angle(deg2rad(10), deg2rad(0))   ≈ deg2rad(-10)
        @test diff_angle(deg2rad(0),  deg2rad(10))  ≈ deg2rad(10)
        @test diff_angle(deg2rad(359), deg2rad(1))  ≈ deg2rad(2)
        @test diff_angle(deg2rad(1),  deg2rad(359)) ≈ deg2rad(-2)
        @test diff_angle(pi/3, pi/5) ≈ pi/5 - pi/3
        @test diff_angle(1.0, 1.0) == 0.0

        # A tiny negative difference must stay tiny. The old code returned ≈2π,
        # which broke the convergence test in geocentric_planet.
        @test abs(diff_angle(0.5, 0.5 - 1e-9)) < 1e-8

        for a in range(0, 2pi, length=13), b in range(0, 2pi, length=17)
            d = diff_angle(a, b)
            @test -pi - 1e-12 <= d <= pi + 1e-12
            @test angdist(a + d, b) < 1e-12              # lands on b
            if abs(d) < pi - 1e-9
                @test diff_angle(b, a) ≈ -d atol=1e-12   # antisymmetric
            end
        end
    end

    @testset "dms_to_d / d_to_dms" begin
        @test dms_to_d(10, 45, 0)  == 10.75
        @test dms_to_d(-10, 45, 0) == -10.75
        @test dms_to_d(0, -30, 0)  == -0.5
        @test dms_to_d(0, 0, -36)  == -0.01

        @test d_to_dms(45.5) == (45, 30, 0.0)
        # sign lives on the first non-zero component
        @test d_to_dms(-10.75) == (-10, 45, 0.0)
        @test d_to_dms(-0.5)[1] == 0
        @test d_to_dms(-0.5)[2] == -30

        for x in (-359.5, -10.75, -0.5, -0.0083, 0.0, 0.25, 45.5, 123.456789, 359.999)
            @test dms_to_d(d_to_dms(x)...) ≈ x atol=1e-9
        end
    end

    @testset "hms <-> fractional day" begin
        @test hms_to_fday(12, 0, 0) == 0.5
        @test hms_to_fday(6, 0, 0)  == 0.25
        @test hms_to_fday(0, 0, 86.4) ≈ 0.001

        # Non-zero fractional seconds avoid the 59.999999.. / 0.0 truncation edge
        for (h, m, s) in ((0, 0, 0.5), (6, 30, 15.5), (13, 10, 46.25), (23, 59, 59.5))
            r = fday_to_hms(hms_to_fday(h, m, s))
            @test r[1] == h
            @test r[2] == m
            @test r[3] ≈ s atol=1e-6
        end

        @test radianstime_to_fday(pi) ≈ 0.5
        @test hangle_to_dec_deg(6, 0, 0) ≈ 90.0
        @test hangle_to_dec_deg(24, 0, 0) ≈ 0.0 atol=1e-12     # wraps
    end

    @testset "polynomial evaluation" begin
        t = 0.37
        expected = 1.1 + 2.2t + 3.3t^2 + 4.4t^3
        @test polynomial([1.1, 2.2, 3.3, 4.4], t) ≈ expected
        @test polynomial((1.1, 2.2, 3.3, 4.4), t) ≈ expected
        x = t
        @test (@polynomial_horner(x, 1.1, 2.2, 3.3, 4.4)) ≈ expected
        @test polynomial([5.0], 123.0) == 5.0
    end

    @testset "interpolation" begin
        # interpolate3 is exact for quadratics sampled at x = -1, 0, 1
        f(x) = 3x^2 - 2x + 5
        ys = [f(-1), f(0), f(1)]
        for n in -1:0.25:1
            @test interpolate3(n, ys) ≈ f(n)
        end
        @test_throws ErrorException interpolate3(1.5, ys)
        @test_throws ErrorException interpolate3(-1.5, ys)

        @test interpolate_angle3(0, [0, 30, 60]) ≈ 30.0 atol=0.01
        @test_throws ErrorException interpolate_angle3(2, [0, 30, 60])
    end

    @testset "quadratic_roots" begin
        r = quadratic_roots(1, -3, 2)
        @test sort(collect(r)) ≈ [1.0, 2.0]
        @test quadratic_roots(1, -2, 1) == (1.0, 1.0)      # double root
        @test quadratic_roots(1, 0, 1)  == (false, false)  # no real roots
    end
end
