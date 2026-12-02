using Test, Astro

@testset "calendar" begin

    @testset "leap years" begin
        @test is_leap_year(2000)
        @test is_leap_year(2024)
        @test !is_leap_year(1900)
        @test !is_leap_year(2100)
        @test !is_leap_year(2023)
        @test is_leap_year(1900, false)      # every 4th year in the Julian calendar
        @test !is_leap_year(333, false)
    end

    # Reference values: Meeus, Astronomical Algorithms 2nd ed., chapter 7
    @testset "cal_to_jd reference values" begin
        gregorian = [
            (2000, 1, 1.5,  2451545.0),
            (1957, 10, 4.81, 2436116.31),
            (1987, 1, 27.0, 2446822.5),
            (1987, 6, 19.5, 2446966.0),
            (1988, 1, 27.0, 2447187.5),
            (1988, 6, 19.5, 2447332.0),
            (1900, 1, 1.0,  2415020.5),
            (1600, 1, 1.0,  2305447.5),
            (1600, 12, 31.0, 2305812.5),
        ]
        for (y, m, d, jd) in gregorian
            @test cal_to_jd(y, m, d) ≈ jd atol=1e-6
        end

        julian = [
            (837, 4, 10.3,   2026871.8),
            (333, 1, 27.5,   1842713.0),
            (-123, 12, 31.0, 1676496.5),
            (-122, 1, 1.0,   1676497.5),
            (-1000, 7, 12.5, 1356001.0),
            (-1000, 2, 29.0, 1355866.5),
            (-1001, 8, 17.9, 1355671.4),
            (-4712, 1, 1.5,  0.0),
        ]
        for (y, m, d, jd) in julian
            @test cal_to_jd(y, m, d, false) ≈ jd atol=1e-6
        end
    end

    @testset "jd_to_cal round trips" begin
        # Gregorian: restricted to post-reform years, where the algorithm is defined
        for y in (1583, 1900, 1999, 2000, 2024, 2100, 2400), m in 1:12, d in (1.0, 15.5, 28.25)
            yr, mo, day = jd_to_cal(cal_to_jd(y, m, d))
            @test yr == y
            @test mo == m
            @test day ≈ d atol=1e-6
        end
        # Julian calendar over a wide range, including negative years
        for y in (-4000, -1000, -1, 0, 1, 837, 1000, 1582), m in 1:12, d in (1.0, 15.5, 28.25)
            yr, mo, day = jd_to_cal(cal_to_jd(y, m, d, false), false)
            @test yr == y
            @test mo == m
            @test day ≈ d atol=1e-6
        end
    end

    @testset "jd_to_date / date_to_jd" begin
        jd = date_to_jd(2024, 3, 15, 6, 30, 15.5)
        y, mo, d, h, m, s = jd_to_date(jd)
        @test (y, mo, d, h, m) == (2024, 3, 15, 6, 30)
        @test s ≈ 15.5 atol=1e-3
    end

    @testset "day of week (0 = Sunday)" begin
        @test jd_to_day_of_week(cal_to_jd(2000, 1, 1))  == 6   # Saturday
        @test jd_to_day_of_week(cal_to_jd(1954, 6, 30)) == 3   # Wednesday
        @test jd_to_day_of_week(cal_to_jd(1978, 11, 14)) == 2  # Tuesday
    end

    @testset "day of year" begin
        @test cal_to_day_of_year(1978, 11, 14) == 318
        @test cal_to_day_of_year(1988, 4, 22) == 113
        @test day_of_year_to_cal(1978, 318) == (11, 14)
        @test day_of_year_to_cal(1988, 113) == (4, 22)

        for yr in (1900, 2000, 2023, 2024)
            ndays = is_leap_year(yr) ? 366 : 365
            for N in 1:ndays
                mo, d = day_of_year_to_cal(yr, N)
                @test cal_to_day_of_year(yr, mo, d) == N
            end
        end
    end

    @testset "easter" begin
        known = Dict(1991 => (3, 31), 1992 => (4, 19), 1993 => (4, 11),
                     2000 => (4, 23), 2019 => (4, 21), 2024 => (3, 31),
                     2025 => (4, 20))
        for (yr, md) in known
            @test easter(yr) == md
        end
        @test easter(179, false) == (4, 12)    # Meeus example 8.b, Julian calendar
    end

    @testset "jd_to_jcent" begin
        @test jd_to_jcent(2451545.0) == 0.0
        @test jd_to_jcent(2451545.0 + 36525) ≈ 1.0
    end

    @testset "is_dst (EU rule: last Sunday March .. last Sunday October, 01:00 UT)" begin
        # 2026: clocks change on Sunday 29 March and Sunday 25 October
        @test !is_dst(cal_to_jd(2026, 1, 15) + 0.5)
        @test  is_dst(cal_to_jd(2026, 7, 1) + 0.5)
        @test !is_dst(cal_to_jd(2026, 3, 29) + 0.5 / 24)   # 00:30 UT
        @test  is_dst(cal_to_jd(2026, 3, 29) + 1.5 / 24)   # 01:30 UT
        @test  is_dst(cal_to_jd(2026, 10, 25) + 0.5 / 24)  # 00:30 UT
        @test !is_dst(cal_to_jd(2026, 10, 25) + 1.5 / 24)  # 01:30 UT
        @test !is_dst(cal_to_jd(2026, 12, 25) + 0.5)
    end
end
