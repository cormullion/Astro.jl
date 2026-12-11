# Planet positions

## Where in the sky?

This code can be used to find the position of a planet in the sky, on a specific date and time, at a specific location on earth.

```@example
using Astro, Dates

format_hms(ra) = (
    h_m_s = fday_to_hms(ra / 2π);
    string(Int(h_m_s[1]), "h ", Int(h_m_s[2]), "m ",  h_m_s[3], "s ")
)

function format_dms(dec_rad)
    d, m, s = d_to_dms(abs(rad2deg(dec_rad)))
    return string(dec_rad < 0 ? "-" : "+", "$(d)° $(m)′ $(s)″", )
end

function compass(az_rad)
    return ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][mod1(round(Int, rad2deg(az_rad) / 45) + 1, 8)]
end

function planet_position(name, dt_utc::DateTime, lat_deg, lon_deg)
    set_latitude(deg2rad(lat_deg))
    set_longitude(deg2rad(lon_deg))  # east-positive
    secs  = second(dt_utc) + millisecond(dt_utc) / 1000
    # UT
    jd_ut = date_to_jd(year(dt_utc), month(dt_utc), day(dt_utc), hour(dt_utc), minute(dt_utc), secs)      
    # dynamical time
    jd    = jd_ut + deltaT_seconds(jd_ut) / 86400               
    eps   = true_obliquity(jd)
    dpsi  = nut_in_lon(jd)
    # needs UT
    gst   = apparent_sidereal_time_greenwich(jd_ut)             
    ra, dec = geocentric_planet(jd, name, dpsi, eps, days_per_second)
    # local hour angle
    H       = gst + get_longitude() - ra                        
    # azimuth from north, clockwise
    az, alt = equ_to_horiz(H, dec)                              
    return (ra, dec, az, alt)
end

planet = "Jupiter"
location = (50.7250381, -3.5247326)
ra, dec, az, alt = planet_position(planet, Dates.now(), location...)

println(string(planet, "\n", 
    " Date:  ", Dates.now(), "\n",
    " RA:    ", format_hms(ra), "\n", 
    " Dec:  ",  format_dms(dec), "\n", 
    " Az:    ", rad2deg(az), "\n", 
    "   :    ", compass(az), "\n", 
    " Alt:  ", rad2deg(alt), "\n", 
    alt > 0 ? " above horizon" : "below horizon"))
```

## Where is Pluto?

After all, Pluto is also a planet:

```@example
using Astro, Dates

planet = "Pluto"
location = (50.7250381, -3.5247326)
set_longitude(deg2rad(last(location)))
set_latitude(deg2rad(first(location)))

jd_ut = cal_to_jd(Dates.now())
# dynamical time
jd    = jd_ut + deltaT_seconds(jd_ut) / 86400                                    
eps  = true_obliquity(jd)                       # radians
dpsi = nut_in_lon(jd)                           # radians
gst  = apparent_sidereal_time_greenwich(jd_ut)  # radians, needs UT
ra_pluto_rad, dec_pluto_rad = Astro.apparent_pluto(jd, dpsi, eps)
# local hour angle
H       = gst + get_longitude() - ra_pluto_rad                        
# azimuth from north, clockwise
az, alt = equ_to_horiz(H, dec_pluto_rad)    

println("Pluto")
println("RA :", rad2deg(ra_pluto_rad))
println("Dec :", rad2deg(dec_pluto_rad))
println("Azi ", rad2deg(az), "°")
println("Alt: ", rad2deg(alt), "°")
```
