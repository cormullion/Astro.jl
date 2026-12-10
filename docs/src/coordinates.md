# Coordinates

The algorithms in this package come from Jean Meeus,
*Astronomical Algorithms* (2nd ed., 1998). You should refer
to this for all details about what is going on in the code.

## Conventions

Angles

**Radians**, everywhere, unless a function name or argument says otherwise (`d_to_dms`, `dms_to_d` and `hangle_to_dec_deg` work in degrees).

Right ascension

- Radians in `[0, 2π)`; 2π is 24 hours.

Observer's longitude

- Positive east of Greenwich, negative west. Nice is `+7.27°`, London is `−0.1278°`.

Observer's latitude

- Positive north, negative south.

Azimuth

- Measured **from north, clockwise through east**: 0 = N, π/2 = E, π = S, 3π/2 = W. (Meeus defines azimuth from the south, westward. Astro.jl measures azimuth from the north, so a Meeus azimuth `A` becomes `A + 180°`.)

Hour angle `H`

- Measured **westward from the meridian**: zero at transit, positive after transit.

Distances 

- Astronomical units (AU) for planets and the Sun, kilometres for the Moon and for `geodesic_distance`.

### The observer's location

Functions such as `equ_to_horiz`, `local_hour_angle` and
`object_rts_low` refer to the observer's location, which is set using `set_latitude` and `set_longitude` and obtained using `get_latitude` and `get_longitude`.
Radians not degrees!

The default location is the Royal Greenwich Observatory (51.477°N, 0.0147°W) in London, UK.

`geocentric_to_topocentric` expects the observer's latitude, altitude, and longitude as arguments.

### Exported and unexported names

## Overview of the conversion pipeline

The usual path from an ephemeris to a point in the observer's sky is:

```text
ephemeris model                                    observer
  (ecliptic L, B, R)                               (latitude, longitude, altitude)
        │                                                  │
        │  vsop_to_fk5, + nutation, + aberration           │
        ▼                                                  │
 apparent ecliptic (λ, β)                                  │
        │  ecl_to_equ(λ, β, ε)           ε = true_obliquity(jd)
        ▼                                                  │
 geocentric equatorial (α, δ)                              │
        │  geocentric_to_topocentric(φ, h, L, α, δ, Δ, jd) │   (Moon: parallax matters)
        ▼                                                  │
 topocentric equatorial (α′, δ′) ◄─────────────────────────┘
        │  H = θ₀ + L − α′               θ₀ = apparent_sidereal_time_greenwich(jd_ut)
        ▼
 hour angle H, declination δ′
        │  equ_to_horiz(H, δ′)           
        ▼
 horizontal (azimuth, altitude)
```

### Quick reference

| Function | Job |
| ---- | --- |
| `ecl_to_equ` | ecliptic → equatorial |
| `equ_to_ecl` | equatorial → ecliptic |
| `equ_to_horiz` | (H, δ) → horizontal |
| `geocentric_to_topocentric` | geocentric → topocentric |
| `local_hour_angle` | (α, θ₀) → H |
| `geographical_to_geocentric_lat` | geographic → geocentric latitude |
| `vsop_to_fk5` | VSOP87 → FK5 ecliptic |
| `geocentric_planet` | heliocentric planet → apparent (α, δ) |

## Celestial coordinates

`ecl_to_equ(long, lat, obliquity)` → `(ra, dec)`

Convert ecliptic coordinates to equatorial coordinates. Returns right ascension in `[0, 2π)` and declination in `[−π/2, π/2]`, both in radians.

For apparent positions use the true obliquity (`true_obliquity(jd)`) and an ecliptic longitude that already includes nutation and aberration.

```julia
# Meeus example 13.a: Pollux
eps = deg2rad(23.4392911)
ra, dec = ecl_to_equ(deg2rad(113.215630), deg2rad(6.684170), eps)
rad2deg(ra) / 15     # => 7.755263  (7h 45m 18.95s)
rad2deg(dec)         # => 28.026183  (+28° 01′ 34.26″)
```

`equ_to_ecl(ra, declin, obliquity)` → `(long, lat)`

The inverse of `ecl_to_equ` [Meeus-1998: equations 13.1, 13.2].
Longitude is returned in `[0, 2π)`. Latitude is in `[−π/2, π/2]`.

```julia
long, lat = equ_to_ecl(ra, dec, eps)
rad2deg(long), rad2deg(lat)     # => (113.215630, 6.684170)
```

`equ_to_horiz(H, decl)` → `(azimuth, altitude)`

Convert hour angle and declination to horizontal coordinates for the observer at their latitude.

Returns azimuth from north, clockwise, in radians, and geometric altitude above the horizon in radians. There is no atmospheric refraction.

```julia
# Meeus example 13.b: Venus from Washington, 1987 Apr 10, 19:21 UT
set_latitude(deg2rad(dms_to_d(38, 55, 17)))
az, alt = equ_to_horiz(deg2rad(64.352133), deg2rad(-6.719892))
rad2deg(az)     # => 248.0337   (Meeus: 68.0337° from the south)
rad2deg(alt)    # => 15.1249
```

`geocentric_to_topocentric(phi, H, L, ra, decl, d, jd)` → `(ra′, decl′)`

Convert geocentric equatorial coordinates to topocentric ones, correcting for 
**diurnal parallax** [Meeus-1998: equations 40.2, 40.3].
The correction is large for the Moon (up to about 1°), small for planets, and negligible for stars.

| Argument | Meaning |
|---|---|
| `phi` | observer's geographic latitude, radians |
| `H` | observer's altitude above sea level, **metres** |
| `L` | observer's longitude, radians, **east positive** |
| `ra` | geocentric right ascension, radians |
| `decl` | geocentric declination, radians |
| `d` | distance of the body, **AU** (Moon: `dist_km / km_per_au`) |
| `jd` | Julian Day in **UT** (used for the sidereal time) |

Returns topocentric right ascension and declination in radians. YOu should suply the location, this function does not use the global observer location values.

```julia
# Meeus example 40.a: Mars from Palomar, 2003 Aug 28, 03:17 UT
jd_ut = date_to_jd(2003, 8, 28, 3, 17, 0)
ra, dec = geocentric_to_topocentric(
    deg2rad(33.356111),      # latitude, 33° 21′ 22″ N
    1706,                    # altitude, metres
    deg2rad(-116.8625),      # longitude, 116.8625° W  → negative
    deg2rad(339.530208),     # geocentric RA
    deg2rad(-15.771083),     # geocentric declination
    0.37276,                 # distance, AU
    jd_ut)
rad2deg(ra) / 15     # => 22.63571  (22h 38m 08.54s; geocentric 22h 38m 07.25s)
rad2deg(dec)         # => -15.7750  (−15° 46′ 30″)
```

## Observer and the Earth's shape

### `set_latitude(lat)` and `set_longitude(long)`

Set the observer's position (`src/utils.jl`).

- `set_latitude(lat)`: radians, positive north.
- `set_longitude(long)`: radians, positive east of Greenwich.

```julia
set_latitude(deg2rad(dms_to_d(42, 21, 37))) # Boston, USA
# => 0.7393263192816092
set_longitude(deg2rad(dms_to_d(-71, 3, 28))) # Boston USA
# => -1.2401921813726817
```

Read the currently set values with `get_latitude()` and `get_longitude()`.

`geographical_to_geocentric_lat(phi, H)` → `(phi1, rho_sin, rho_cos)`

Convert geographic (geodetic) latitude to geocentric latitude, and return the auxiliary quantities `ρ sin φ′` and `ρ cos φ′` used in parallax calculations. `phi` is the geographic latitude (radians), `H` is the altitude above sea level (metres).

```julia
# Meeus example 11.a: Palomar, 33° 21′ 22″ N, 1706 m
phi1, rs, rc = geographical_to_geocentric_lat(deg2rad(33.356111), 1706)
rad2deg(phi1)   # => 33.1796
rs, rc          # => (0.546861, 0.836339)
```

The flattening and equatorial radius come from `earth_flattening` and the fixed value 6378140 m. `geocentric_to_topocentric` calls this function internally.

`geodesic_distance(L1, B1, L2, B2)` → kilometres

Distance between two points on the Earth's surface, accurate to roughly 50 m.

- `L1, B1`: longitude and latitude of point 1, radians.
- `L2, B2`: longitude and latitude of point 2, radians.

Only the *difference* in longitude matters.

### `local_hour_angle(ra, gst)` → radians

```julia
H = Astro.local_hour_angle(ra, apparent_sidereal_time_greenwich(jd_ut))
```

Returns `gst + get_longitude() − ra`.
This is the local sidereal time minus the right ascension, or:

```julia
H = apparent_sidereal_time_greenwich(jd_ut) + longitude_radians - ra
```

## Obliquity and nutation

These supply the numbers that the coordinate conversions need. They are in
`src/nutation.jl` and all take a Julian Day in dynamical time. All return
radians.
w
| Function | Returns | Notes |
|---|---|---|
| `obliquity(jd)` | mean obliquity of the ecliptic | Low precision [Meeus-1998: 22.2]. About 1″ over 2000 years. |
| `obliquity_high(jd)` | mean obliquity | High precision [Meeus-1998: 22.3]. 0.01″ between years 1000 and 3000. |
| `nut_in_lon(jd)` | nutation in longitude, Δψ | High precision series. |
| `nut_in_obl(jd)` | nutation in obliquity, Δε | High precision series. |
| `true_obliquity(jd)` | `obliquity_high(jd) + nut_in_obl(jd)` | Use this as `ε` for apparent positions. |
| `nut_in_ra(jd)` | nutation in right ascension (equation of the equinoxes) | Used by `apparent_sidereal_time_greenwich`. |

```julia
eps  = true_obliquity(jd_tt)
dpsi = nut_in_lon(jd_tt)
```

Always pass an explicit obliquity (usually `true_obliquity(jd)`) to `ecl_to_equ` and
`equ_to_ecl`.

## Ephemeris frames: from orbital models to the sky

`vsop_to_fk5(jd, L, B)` → `(L′, B′)`

Rotate VSOP87 ecliptic coordinates to the FK5 reference frame
[Meeus-1998: p. 219].

`jd` is dynamical time. `L` and `B` are in radians. The correction is small (about 0.09″ in longitude) but is needed to reach full VSOP87 precision.

`vsop87d_dimension(jd, planet)` → `(L, B, R)`

Heliocentric ecliptic longitude, latitude (radians) and radius (AU) of a planet,
for the mean equinox and ecliptic of date. `jd` is dynamical time.
Valid planet names are `"Mercury"`, `"Venus"`, `"Earth"`, `"Mars"`,
`"Jupiter"`, `"Saturn"`, `"Uranus"` and `"Neptune"`.

`geocentric_planet(jd, planet, deltaPsi, epsilon, delta)` → `(ra, dec)`

Apparent geocentric equatorial coordinates of a planet, corrected for
light-time, FK5, nutation and aberration.

| Argument | Meaning |
|---|---|
| `jd` | Julian Day, dynamical time |
| `planet` | planet name, as above |
| `deltaPsi` | nutation in longitude, radians (`nut_in_lon(jd)`) |
| `epsilon` | true obliquity, radians (`true_obliquity(jd)`) |
| `delta` | light-time convergence tolerance, **in days** (use `days_per_second` for 1 s) |

Raises an error if the light-time iteration does not converge in 30 steps.

```julia
ra, dec = geocentric_planet(jd_tt, "Mars",
 nut_in_lon(jd_tt), true_obliquity(jd_tt), days_per_second)
```

`sun_dimension3(jd)` → `(L, B, R)`

Geocentric ecliptic longitude, latitude (radians) and distance (AU) of the Sun,
computed as the Earth's heliocentric position reversed. `jd` is
dynamical time. To get apparent coordinates:

```julia
L, B, R = sun_dimension3(jd)
L += nut_in_lon(jd) + aberration_low(R)     # nutation and aberration
L, B = vsop_to_fk5(jd, L, B)
ra, dec = ecl_to_equ(L, B, true_obliquity(jd))
```

`aberration_low(R)` → radians

Aberration correction to the Sun's longitude for distance `R` in AU
[Meeus-1998: p. 164]. The result (about −20.5″) is added to the
longitude.

`rectangular_md(jd)` → `(X, Y, Z)`

The Sun's rectangular equatorial coordinates in AU, referred to the mean
equinox of date. `jd` is dynamical time.

`geocentric_pluto(jd)` → `(x, y, z)`

Geocentric rectangular coordinates of Pluto in AU, rotated to the J2000.0
equatorial frame. `heliocentric_pluto(jd)` is its heliocentric
(spherical) counterpart.

`moon_dimension3(jd)` → `(long, lat, dist_km)`

Geocentric ecliptic longitude and latitude (radians) and distance in
**kilometres** from the simplified ELP-2000 series [Meeus-1998: chapter 47].
Exported. `jd` is dynamical time. Add `nut_in_lon(jd)` to the longitude and
use `ecl_to_equ` as for the Sun. Divide the distance by `km_per_au` before
passing it to `geocentric_to_topocentric`.



### Constants

Useful constants include: 

- `km_per_au` (149 597 870),
- `earth_equ_radius` (6378.14 km), 
- `earth_flattening` (1/298.257),
- `earth_pol_to_equ_radius`, 
- `standard_rst_altitude` (−0.5667°, in radians),
- `sun_rst_altitude` (−0.8333°, in radians).

## Interpolation and polynomial helpers

### `interpolate3(n, y)` and `interpolate_angle3(n, y)`

Three-point interpolation from equally spaced tabular values
[Meeus-1998: equation 3.3]. `n` is the interpolating factor in `[−1, 1]`, where
`0` is the middle value, and `y` holds three values. An error is raised if `n`
is outside the range. Use `interpolate_angle3` for angles in radians that may
cross 0 or 2π (for example right ascensions of 359°, 0°, 1°). It handles the
wrap-around via `diff_angle`.

### `quadratic_interpolation(x_list, y_list)` and `quadratic_roots(a, b, c)`

`quadratic_interpolation` finds the least-squares quadratic `a x² + b x + c`
through a list of points and returns `(a, b, c)`. `quadratic_roots` returns the two real roots, or
`(false, false)` when there are none.

### `polynomial(coefficients, x)` and `@polynomial_horner(x, c0, c1, ...)`

Evaluate `c0 + c1·x + c2·x² + …`. `polynomial` takes the coefficients as a
collection (constant term first). The macro `@polynomial_horner` expands at
compile time to Horner form, and takes `x` **first**, the opposite order to
`polynomial`.

```julia
polynomial((1.1, 2.2, 3.3, 4.4), t)
@polynomial_horner(t, 1.1, 2.2, 3.3, 4.4)       # same value
```

