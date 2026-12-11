# Pitfalls

Working with any astronomy software can be challenging, and
so working with Astro.jl isn't going to be entirely
straightforward. Here are a few tips that can be offered to
save you a bit of grief later.

**Longitude sign** Positive values for longitude are
measured east of the Greenwich meridian. So don't enter
`21.8954` for Reykjavik because this places you in Siberia! Using the
wrong sign in the hour-angle formula shifts every result by
twice the longitude (about 39 minutes of time for
Amsterdam).

**Degrees versus radians** Radians are used throughout.
Wrap degrees in `deg2rad(...)`. There a few obvious exceptions:
`d_to_dms`, `dms_to_d` and `hangle_to_dec_deg`.

**UT versus dynamical time** Sidereal time and topocentric
corrections take UT. But ephemeris, nutation, and obliquity
functions take dynamical time. Convert using
`deltaT_seconds`.

**Parallax for the Moon** `geocentric_to_topocentric` is
needed for the Moon. It changes the altitude by up to about
1°. The library function `moon_altitude` is geocentric only.

**No refraction** Altitudes are geometric. Near the horizon
the real Sun and Moon appear about 0.5° higher.

**Observer global state** `equ_to_horiz`,
`local_hour_angle` and `object_rts_low` use the global
values for latitude and longitude (whatever
`set_latitude` and `set_longitude` set). Using the 
wrong location is a common source of wrong answers in scripts that
mix places.

**Distances** `geocentric_to_topocentric` wants AU, but
`moon_dimension3` returns kilometres.

**Valid date ranges** `pesach` and `jewish_new_year` cover
Gregorian 1583–3429, and the Islamic conversions start in
622. `deltaT_seconds` is only reliable near the present.