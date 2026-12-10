# The Sun and Moon

## Position of the Sun and Moon from Reykjavik, Iceland

Problem: find the positions of the Sun and Moon in the sky over Reykjavik, Iceland, at 17:48 UT on 12 August 2026.

```@example
using Astro, Dates

set_latitude(deg2rad(64.1355))
# longitudes are "east positive": Iceland is west
set_longitude(deg2rad(-21.8954))               

# UT
jd_ut = date_to_jd(2026, 8, 12, 17, 48, 0)      
# dynamical time
jd    = jd_ut + deltaT_seconds(jd_ut) / 86400  

eps  = true_obliquity(jd)
dpsi = nut_in_lon(jd)
gst  = apparent_sidereal_time_greenwich(jd_ut)

# Sun: apparent position
L, B, R = sun_dimension3(jd)
L += dpsi + aberration_low(R)
L, B = vsop_to_fk5(jd, L, B)
ra_sun, dec_sun = ecl_to_equ(L, B, eps)
az_sun, alt_sun = equ_to_horiz(gst + get_longitude() - ra_sun, dec_sun)

# Moon: apparent position, with parallax
l, b, dist_km = moon_dimension3(jd)
ra_moon, dec_moon = ecl_to_equ(l + dpsi, b, eps)
ra_t, dec_t = geocentric_to_topocentric(get_latitude(), 0, get_longitude(), ra_moon, dec_moon, dist_km / km_per_au, jd_ut)
az_moon, alt_moon = equ_to_horiz(gst + get_longitude() - ra_t, dec_t)

for (name, az, alt) in (("Sun", az_sun, alt_sun), ("Moon", az_moon, alt_moon))
    println(name, ": azimuth ", round(rad2deg(az); digits=2),
            "°, altitude ", round(rad2deg(alt); digits=2), "°")
end
```
The sun and moon are both are in the south-west and, unusually, very close together. This was the day of the total solar eclipse, which was visible from Reykjavik, Iceland. 

The Moon's geocentric altitude would be about 35.6°. The 0.8° difference comes entirely from `geocentric_to_topocentric`.
