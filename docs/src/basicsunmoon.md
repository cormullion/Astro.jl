# The Sun and Moon

This code calculates the position (in the sky) of the sun and moon for a particular date and time, for a particular location in Spain.

```julia
using Astro, Dates

# Burgos in Spain
# 42°21′00″N 3°42′24″W
set_latitude(deg2rad(dms_to_d(42, 21, 0)))
set_longitude(deg2rad(dms_to_d(-3, 42, 24)))

#Central European Summer Time (CEST) is 2 hours ahead
jd_ut = date_to_jd(2026, 8, 12, 18, 29, 0)
jd    = jd_ut + deltaT_seconds(jd_ut) / 86400

eps  = true_obliquity(jd)
dpsi = nut_in_lon(jd)
gst  = apparent_sidereal_time_greenwich(jd_ut)

# Sun (apparent, VSOP87)
L, B, R = sun_dimension3(jd)
L += dpsi + aberration_low(R)
L, B = vsop_to_fk5(jd, L, B)
ra_sun, dec_sun = ecl_to_equ(L, B, eps)
az_sun, alt_sun = equ_to_horiz(gst + longitude - ra_sun, dec_sun)

# Moon (apparent, with topocentric parallax)
l, b, dist_km = moon_dimension3(jd)
ra_moon, dec_moon = ecl_to_equ(l + dpsi, b, eps)
ra_t, dec_t = geocentric_to_topocentric(latitude, 0, longitude, ra_moon, dec_moon,
                                        dist_km / km_per_au, jd_ut)
az_moon, alt_moon = equ_to_horiz(gst + longitude - ra_t, dec_t)

for (name, az, alt) in (("Sun", az_sun, alt_sun), ("Moon", az_moon, alt_moon))
    println(name, "\t azimuth ", round(rad2deg(az); digits=2),
            "°, altitude ", round(rad2deg(alt); digits=2), "°")
end
```

THe output from this code is:

```julia
Sun      azimuth 282.55°, altitude 8.24°
Moon     azimuth 282.53°, altitude 8.24°
```

This date, time, and location specify the moment of totality for the 2026 total eclipse.
