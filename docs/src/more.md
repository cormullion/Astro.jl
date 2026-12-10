## Misc

Where is Mars at the moment?

```@example
using Astro, Dates

ut = DateTime(2026, 12, 9, 4, 0, 0)          # UTC
jd_ut = Dates.datetime2julian(ut)
jd_tt = jd_ut + deltaT_seconds(jd_ut) / 86400   # dynamical time

set_latitude(deg2rad(51.5074))
set_longitude(deg2rad(-0.1278))                 # east-positive: London is west

ra, dec = geocentric_planet(jd_tt, "Mars", nut_in_lon(jd_tt),
true_obliquity(jd_tt), days_per_second)

H = apparent_sidereal_time_greenwich(jd_ut) + get_longitude() - ra
az, alt = equ_to_horiz(H, dec)                  # az is from north, clockwise

az_degrees, alt_degrees = rad2deg(az), rad2deg(alt)

println("UTC: ", ut)
println("Mars: altitude $(round(alt_degrees; digits=2))°, azimuth $(round(az_degrees; digits=2))°")
println(alt_degrees > 0 ? "Above the horizon" : "Below the horizon")
```

```
UTC: 2026-12-09T04:00:00
Mars: altitude 47.49°, azimuth 150.71°
Above the horizon
```
