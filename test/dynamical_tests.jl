using Test, Astro

@testset "dynamical time" begin

    @testset "deltaT_seconds: Meeus examples" begin
        # 1990 January 27, 0h UT: ΔT = 57 s
        @test deltaT_seconds(cal_to_jd(1990, 1, 27)) ≈ 57 atol=1
        # 1977 February 18: ΔT = 48 s
        @test deltaT_seconds(cal_to_jd(1977, 2, 18) + hms_to_fday(3, 37, 40)) ≈ 48 atol=1
    end

    @testset "deltaT_seconds: never throws, always finite" begin
        # 2012 used to hit `deltat_table_end[deltat_table][1]` (indexing an Int).
        for yr in 1000:5:2100
            for mo in (1, 6, 12)
                v = deltaT_seconds(cal_to_jd(yr, mo, 15))
                @test v isa Real
                @test isfinite(v)
            end
        end
        @test isfinite(deltaT_seconds(cal_to_jd(2012, 1, 1)))
        @test isfinite(deltaT_seconds(cal_to_jd(2012, 6, 15)))
        @test isfinite(deltaT_seconds(cal_to_jd(2012, 12, 31)))
    end

    @testset "deltaT_seconds: continuity where the data ends (2012)" begin
        before = deltaT_seconds(cal_to_jd(2011, 12, 31))
        after  = deltaT_seconds(cal_to_jd(2012, 1, 2))
        @test abs(after - before) < 3
    end

    @testset "deltaT_seconds: plausible for current dates" begin
        # Observed ΔT is roughly 69–72 s in the 2020s. The old extrapolation
        # gave ≈103 s for 2026.
        for yr in 2020:2030
            @test 60 < deltaT_seconds(cal_to_jd(yr, 7, 1)) < 90
        end
    end

    @testset "dt_to_ut" begin
        for jd in (2415020.5, 2447892.5, 2451545.0, 2459000.5)
            @test dt_to_ut(jd) ≈ jd - deltaT_seconds(jd) / 86400 atol=1e-12
        end
    end

    @testset "tdt_to_bdt: periodic term is at most ~1.7 ms" begin
        # TDB - TT amplitude is 0.001658 s ≈ 1.92e-8 days. The old code passed
        # degrees to sin() and added seconds to a Julian Day.
        jds = 2451545.0 .+ (0:10:365)
        diffs = [tdt_to_bdt(jd, jd) - jd for jd in jds]
        @test all(abs.(diffs) .< 2.5e-8)
        @test maximum(abs.(diffs)) > 1.0e-8          # but it isn't identically zero
    end
end
