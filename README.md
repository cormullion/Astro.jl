# Astro.jl - astronomy formulas

| **Documentation**                                  | **Build Status**                          | **Tests and Coverage**          |
|:--------------------------------------------------:|:-----------------------------------------:|:-------------------------------:|
| [![][docs-stable-img]][docs-stable-url]            | [![Build Status][ci-img]][ci-url]         | [![][codecov-img]][codecov-url] |
| [![][docs-development-img]][docs-development-url]  | [![PkgEval][pkgeval-img]][pkgeval-url]    | [![Aqua QA](https://juliatesting.github.io/Aqua.jl/dev/assets/badge.svg)](https://github.com/JuliaTesting/Aqua.jl) |

## About this package

This module provies some astronomical algorithms, for finding out sun positions, moon phases, etc, It implements some of formulae published by the famous Jean Meeus, Belgian meteorologist and astronomer specializing in celestial mechanics, spherical astronomy, and mathematical astronomy.

This Julia code is very old, from 2014 or so. It was written while I was learning Julia, for versions 0.2 and 0.3, and the code looks to have aged poorly. I've kept it for nostalgic reasons... :) 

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

```

This returns the value

```
(22, 33, 29.10833089183143) # RA 22 33 29.1.
```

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
