# The Sun and Moon

## Position of the Sun and Moon from Reykjavik, Iceland

Problem: find the positions of the Sun and Moon in the sky over Reykjavik, Iceland, at 17:48 UT on 12 August 2026.

```@example
using Astro, Dates

set_latitude(deg2rad(64.1355))
# longitudes are "east positive": Iceland 
# is west of the prime meridian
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

The sun and moon are both are in the south-west and, unusually, in the same position in the sky. This was the day of the total solar eclipse, which was visible from Reykjavik, Iceland. 


## Analemma

Find the position in the sky of the sun at noon for every day in the year 2027. As seen from Heidelberg, in Germany, which has coordinates 49°25′N 08°43′E .

```@example
using Astro, Dates, TimeZones

start_date = ZonedDateTime(2027, 1, 1, 12, 0, 0, tz"Europe/Berlin")
end_date = ZonedDateTime(2027, 12, 31, 12, 0, 0, tz"Europe/Berlin")

julian_dates = TimeZones.zdt2julian(start_date):TimeZones.zdt2julian(end_date)

function sun_az_alt(jd, latitude, longitude)
    set_latitude(latitude)
    set_longitude(longitude)
    eps = true_obliquity(jd)
    dpsi = nut_in_lon(jd)
    gst = apparent_sidereal_time_greenwich(jd)
    L, B, R = sun_dimension3(jd)
    L += dpsi + aberration_low(R)
    L, B = vsop_to_fk5(jd, L, B)
    ra_sun, dec_sun = ecl_to_equ(L, B, eps)
    az_sun, alt_sun = equ_to_horiz(gst + get_longitude() - ra_sun, dec_sun)
    return az_sun, alt_sun
end

# 49°25′N 08°43′E
set_latitude(deg2rad(dms_to_d(49, 25, 0)))
set_longitude(deg2rad(dms_to_d(8, 43, 0)))
positions = Array{Float64}[]
for d in julian_dates
    az, alt = sun_az_alt(d, get_latitude(), get_longitude())
    push!(positions, [rad2deg(az), rad2deg(alt)])
end

using UnicodePlots
scatterplot(first.(positions), last.(positions),
title = "Analemma")
```
