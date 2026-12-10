using Test, Astro, Dates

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
            (2000, 1, 1.5, 2451545.0),
            (1957, 10, 4.81, 2436116.31),
            (1987, 1, 27.0, 2446822.5),
            (1987, 6, 19.5, 2446966.0),
            (1988, 1, 27.0, 2447187.5),
            (1988, 6, 19.5, 2447332.0),
            (1900, 1, 1.0, 2415020.5),
            (1600, 1, 1.0, 2305447.5),
            (1600, 12, 31.0, 2305812.5),
        ]
        for (y, m, d, jd) in gregorian
            @test cal_to_jd(y, m, d) ≈ jd atol = 1.0e-6
        end

        julian = [
            (837, 4, 10.3, 2026871.8),
            (333, 1, 27.5, 1842713.0),
            (-123, 12, 31.0, 1676496.5),
            (-122, 1, 1.0, 1676497.5),
            (-1000, 7, 12.5, 1356001.0),
            (-1000, 2, 29.0, 1355866.5),
            (-1001, 8, 17.9, 1355671.4),
            (-4712, 1, 1.5, 0.0),
        ]
        for (y, m, d, jd) in julian
            @test cal_to_jd(y, m, d, false) ≈ jd atol = 1.0e-6
        end

        @test cal_to_jd(DateTime(2000, 1, 1)) == 2451544.5
        @test cal_to_jd(DateTime(2026, 12, 9, 13, 17, 30, 500)) ≈ 2461384.0538252313 atol=1e-9
        @test cal_to_jd(DateTime(2026, 12, 9, 13, 17)) ≈ Dates.datetime2julian(DateTime(2026, 12, 9, 13, 17)) atol=1e-9
    end

    @testset "jd_to_cal round trips" begin
        # Gregorian: restricted to post-reform years, where the algorithm is defined
        for y in (1583, 1900, 1999, 2000, 2024, 2100, 2400), m in 1:12, d in (1.0, 15.5, 28.25)
            yr, mo, day = jd_to_cal(cal_to_jd(y, m, d))
            @test yr == y
            @test mo == m
            @test day ≈ d atol = 1.0e-6
        end
        # Julian calendar over a wide range, including negative years
        for y in (-4000, -1000, -1, 0, 1, 837, 1000, 1582), m in 1:12, d in (1.0, 15.5, 28.25)
            yr, mo, day = jd_to_cal(cal_to_jd(y, m, d, false), false)
            @test yr == y
            @test mo == m
            @test day ≈ d atol = 1.0e-6
        end
    end

    @testset "jd_to_date / date_to_jd" begin
        jd = date_to_jd(2024, 3, 15, 6, 30, 15.5)
        y, mo, d, h, m, s = jd_to_date(jd)
        @test (y, mo, d, h, m) == (2024, 3, 15, 6, 30)
        @test s ≈ 15.5 atol = 1.0e-3
    end

    @testset "day of week (0 = Sunday)" begin
        @test jd_to_day_of_week(cal_to_jd(2000, 1, 1)) == 6   # Saturday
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
        known = Dict(
            1991 => (3, 31), 1992 => (4, 19), 1993 => (4, 11),
            2000 => (4, 23), 2019 => (4, 21), 2024 => (3, 31),
            2025 => (4, 20)
        )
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


    @testset "jewish calendar" begin
        # Pesach = 15 Nisan, Rosh Hashanah = 1 Tishri.
        # `pesach(yr)` takes the *Christian-era* year in which Pesach falls, and
        # `jewish_new_year(yr)` takes the *Jewish* year that is beginning (e.g. 5785).

        @testset "pesach, Gregorian calendar" begin
            # (year, (month, day))
            known = [
                (1583, (4, 7)), (1800, (4, 10)), (1900, (4, 14)),
                (1990, (4, 10)),                  # Meeus' worked example
                (1991, (3, 30)), (1992, (4, 18)), (2000, (4, 20)),
                (2013, (3, 26)), (2023, (4, 6)), (2024, (4, 23)),
                (2025, (4, 13)), (2026, (4, 2)), (2100, (4, 24)),
                (2399, (4, 22)), (3429, (4, 11)),
            ]
            for (yr, md) in known
                @test pesach(yr) == md
            end
        end

        @testset "pesach, every branch of the rule" begin
            # Years that take the j == 1 and j == 0 special cases (the other
            # years take the "j in 2,4,6" or default case).
            @test pesach(1612) == (4, 17)    # j == 1
            @test pesach(1632) == (4, 6)     # j == 1
            @test pesach(1639) == (4, 19)    # j == 1
            @test pesach(1680) == (4, 14)    # j == 0
            @test pesach(1758) == (4, 23)    # j == 0
            @test pesach(1927) == (4, 17)    # j == 0
        end

        @testset "pesach, Julian calendar" begin
            known = [
                (100, (4, 12)), (500, (3, 30)), (1000, (3, 23)),
                (1200, (4, 1)), (1500, (3, 15)), (1582, (4, 7)),
            ]
            for (yr, md) in known
                @test pesach(yr, false) == md
            end
        end

        @testset "pesach invariants, 1583-3429" begin
            for yr in 1583:3429
                m, d = pesach(yr)
                @test m in (3, 4)
                @test 1 <= d <= 31
                # Pesach never falls on a Monday, Wednesday or Friday (0 = Sunday)
                @test !(jd_to_day_of_week(cal_to_jd(yr, m, d)) in (1, 3, 5))
            end
        end

        @testset "jewish_new_year" begin
            # (Jewish year, (Gregorian year, month, day)) of 1 Tishri
            known = [
                (5344, (1583, 9, 17)), (5751, (1990, 9, 20)), (5760, (1999, 9, 11)),
                (5784, (2023, 9, 16)), (5785, (2024, 10, 3)), (5786, (2025, 9, 23)),
                (5787, (2026, 9, 12)), (5800, (2039, 9, 19)),
            ]
            for (A, ymd) in known
                @test jewish_new_year(A) == ymd
            end
        end

        @testset "jewish_new_year is 163 days after Pesach" begin
            for gy in (1583, 1990, 2023, 2024, 2025, 2100)
                m, d = pesach(gy)
                @test cal_to_jd(jewish_new_year(gy + 3761)...) - cal_to_jd(gy, m, d) == 163
            end
        end

        @testset "jewish_new_year invariants, 5344-7190" begin
            for A in 5344:7190
                y, m, d = jewish_new_year(A)
                @test y == A - 3761                       # autumn of Gregorian year A-3761
                # Rosh Hashanah never falls on a Sunday, Wednesday or Friday
                @test !(jd_to_day_of_week(cal_to_jd(y, m, d)) in (0, 3, 5))
            end
            # Hebrew year lengths: 353/354/355 (common), 383/384/385 (leap)
            for A in 5344:7189
                n = cal_to_jd(jewish_new_year(A + 1)...) - cal_to_jd(jewish_new_year(A)...)
                @test n in (353, 354, 355, 383, 384, 385)
            end
        end
    end
end
