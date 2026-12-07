# Astro.jl - astronomy formulas

| **Documentation**                                  | **Build Status**                          | **Tests and Coverage**          |
|:--------------------------------------------------:|:-----------------------------------------:|:-------------------------------:|
| [![][docs-stable-img]][docs-stable-url]            | [![Build Status][ci-img]][ci-url]         | [![][codecov-img]][codecov-url] |
| [![][docs-development-img]][docs-development-url]  | [![PkgEval][pkgeval-img]][pkgeval-url]    | [![Aqua QA](https://juliatesting.github.io/Aqua.jl/dev/assets/badge.svg)](https://github.com/JuliaTesting/Aqua.jl) |

This module provies some low-accuracy astronomical algorithms, for finding out moon phases, etc, It implements some of Jan Meeus' astronomical formulas.

The code is very old, from 2014 or so. It was written while I was learning Julia, for versions 0.2 and 0.3, and the code looks to have aged poorly. I've kept it for nostalgic reasons... :) 

A much better and more comprehensive library of astronomical routines can be found at [JuliaAstro/AstroLib](https://github.com/JuliaAstro/AstroLib.jl).

## Usage

```julia
using Astro
```

What was the Right Ascension and Declination of the Moon on Feb 25 1979 at 16h00m UT?

```julia
jd = date_to_jd(1979, 2, 26, 16, 0, 0);

geoecl_long, geoecl_lat, rad = moon_dimension3(jd);

ra_rad, dec_rad = ecl_to_equ(geoecl_long, geoecl_lat, obliquity(jd));

ra_deg = ra_rad / 2pi |> fday_to_hms

#-> (22, 33, 29.10833089183143) # RA 22 33 29.1
```

What is the current phase of the moon:

```julia
jd = Dates.datetime2julian(now())
moon_illuminated_fraction_high(jd)[1]

#-> 0.12195292764741428
```

What age is it:

```moon_age_location(jd)[1]
#-> 26.54878954261963
```

What is the current Greenwich Sidereal Time:

```julia
apparent_sidereal_time_greenwich(Dates.datetime2julian(now())) |> radianstime_to_fday |> fday_to_hms

#-> (7, 55, 41.038224676074606) or 7:55:41
```

Calculate the apparent position of Venus on 1992 December 20. Apparent RA should be 316.1727 = 21h.078194 = 21h04m41.50. Apparent Declination should be -18.88801 = -18d53m16.8s.

```julia
using Astro, Dates
jd = Dates.datetime2julian(Dates.DateTime(1992, 12, 20, 0, 0, 0))

ra, decl = geocentric_planet(jd, "Venus", nut_in_lon(jd), obliquity_high(jd) , days_per_second)
dayfraction = radianstime_to_fday(ra)
println("Right Ascension: ", fday_to_hms(dayfraction))
#Right Ascension: (21, 4, 43.468973979426664)
println("Declination: ", rad2deg(decl))
#Declination: -18.88572837948753
```

Sun position for times in Amsterdam

```julia
using Astro, Dates

times = collect(DateTime(2023, 6, 21, 10):Hour(1):DateTime(2023, 6, 21, 15));

# latitude=52.35888°, longitude=4.88185°
set_latitude(deg2rad(52.35888))
set_longitude(deg2rad(-4.88185))

for time in times
    jd_ut = Dates.datetime2julian(time)
    jd = jd_ut + deltaT_seconds(jd_ut) / 86400          # UT -> dynamical time

    L, B, R = sun_dimension3(jd)                           # VSOP87, geocentric
    L += nut_in_lon(jd) + aberration_low(R)                # apparent longitude
    L, B = vsop_to_fk5(jd, L, B)
    ra, dec = ecl_to_equ(L, B, true_obliquity(jd))

    H = apparent_sidereal_time_greenwich(jd_ut) - Astro.longitude - ra
    az, alt = equ_to_horiz(H, dec)                         # radians

    azimuth, elevation = rad2deg(az), rad2deg(alt)
    zenith = 90 - elevation

    println(time)
    println("azimuth\t\t ", azimuth)
    println("elevation\t ", elevation)
    println("zenith)\t\t ", zenith)
    println()
end
```
```plain
2023-06-21T10:00:00
azimuth          136.1765583941317
elevation        55.12951773242964
zenith           34.87048226757036

2023-06-21T11:00:00
azimuth          160.35765949164423
elevation        59.973516036048245
zenith           30.026483963951755

2023-06-21T12:00:00
azimuth          188.38088379688222
elevation        60.881488830156385
zenith           29.118511169843615

2023-06-21T13:00:00
azimuth          214.61456644003292
elevation        57.498388717689494
zenith           32.501611282310506

2023-06-21T14:00:00
azimuth          235.51419509326107
elevation        50.99929178448289
zenith           39.00070821551711

2023-06-21T15:00:00
azimuth          251.76382217826892
elevation        42.797811523732605
zenith           47.202188476267395
```

Find all full moons in 2027:

```julia
using Astro

t0 = cal_to_jd(2027, 1, 1)
for i in 1:12
    jde = moon_nearest_phase(t0 + 29.53i, 2)       # 2 = full moon; returns dynamical time
    jd  = jde - deltaT_seconds(jde) / 86400        # TT -> UT
    println(jd_to_date(jd))
end
```

results are a few seconds off from the 


## Reference

Jean Meeus, _Astronomical Algorithms_, second edition, 1998, Willmann-Bell, Inc.

[docs-development-img]: https://img.shields.io/badge/docs-development-blue.svg
[docs-development-url]: http://cormullion.github.io/Astro.jl/dev/

[docs-stable-img]: https://img.shields.io/badge/docs-stable-blue.svg
[docs-stable-url]: http://cormullion.github.io/Astro.jl/dev/

[codecov-img]: https://codecov.io/gh/cormullion/Astro.jl/branch/master/graph/badge.svg
[codecov-url]: https://codecov.io/gh/cormullion/Astro.jl

[ci-img]: https://github.com/cormullion/Astro.jl/workflows/CI/badge.svg
[ci-url]: https://github.com/cormullion/Astro.jl/actions?query=workflow%3ACI

[pkgeval-img]: https://juliaci.github.io/NanosoldierReports/pkgeval_badges/T/Astro.svg
[pkgeval-url]: https://juliaci.github.io/NanosoldierReports/pkgeval_badges/T/Astro.html
