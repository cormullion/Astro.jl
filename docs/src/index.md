
```@raw html
---
layout: home

hero:
  name: Astro.jl
  text: old-school astronomy
  tagline: astronomy algorithms with average accuracy
  actions:
    - theme: brand
      text: text
      link: link
    - theme: alt
      text: View on GitHub
      link: https://github.com/cormullion/Astro.jl
  image:
    src: /assets/logo.svg
    alt: Astro.jl
    dark: /assets/logo.svg # optional: a variant for dark themes
---
```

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

Sun position for times in Amsterdam:

```julia
using Astro, Dates

times = collect(DateTime(2023, 6, 21, 10):Hour(1):DateTime(2023, 6, 21, 15));

# Amsterdam: 52.3740°N, 4.8970°E
set_latitude(deg2rad(52.3740))
# east-positive longitude is 4.8970°
set_longitude(deg2rad(4.8970))

for time in times
    jd_ut = Dates.datetime2julian(time)
    jd = jd_ut + deltaT_seconds(jd_ut) / 86400          # UT -> dynamical time

    L, B, R = sun_dimension3(jd)                           # VSOP87, geocentric
    L += nut_in_lon(jd) + aberration_low(R)                # apparent longitude
    L, B = vsop_to_fk5(jd, L, B)
    ra, dec = ecl_to_equ(L, B, true_obliquity(jd))

    H = apparent_sidereal_time_greenwich(jd_ut) + Astro.longitude - ra
    az, alt = equ_to_horiz(H, dec)                         # radians

    azimuth, elevation = rad2deg(az), rad2deg(alt)
    zenith = 90 - elevation

    println(time)
    println("azimuth\t\t ", azimuth)
    println("elevation\t ", elevation)
    println("zenith\t\t ", zenith)
    println()
end
```
```plain
azimuth = 136.2132244276263°, elevation = 55.125029844527624°
azimuth = 160.39360206459932°, elevation = 59.962391217625665°
azimuth = 188.4054374499555°, elevation = 60.865176055506254°
azimuth = 214.62510861538667°, elevation = 57.48067314589743°
azimuth = 235.5173328800053°, elevation = 50.98308112911184°
azimuth = 251.76525349517195°, elevation = 42.78426540944287°
```

The excellent package SolarPositions.jl, a professional astronomical library, gives the following values:
```
azimuth=136.1908215897601°, elevation=55.13208390809107°
azimuth=160.3753655770986°, elevation=59.974081481305134°
azimuth=188.3992597996431°, elevation=60.87918930278924°
azimuth=214.62987222053295°, elevation=57.493462259959394°
azimuth=235.5258846451899°, elevation=50.992647293443966°
azimuth=251.77304757136397°, elevation=42.790197455865076°
```

Find all full moons in 2027:

```julia
using Astro

t0 = cal_to_jd(2027, 1, 1)
for i in 1:12
    jde = moon_nearest_phase(t0 + 29.53i, 2) # 2 = full moon; returns dynamical time
    jd  = jde - deltaT_seconds(jde) / 86400  # TT -> UT
    println(jd_to_date(jd))
end
```

```
(2027, 1, 22, 12, 17, 21.749529540538788)
(2027, 2, 20, 23, 23, 34.62187170982361)
(2027, 3, 22, 10, 43, 45.91392695903778)
(2027, 4, 20, 22, 27, 7.835091948509216)
(2027, 5, 20, 10, 58, 59.087288081645966)
(2027, 6, 19, 0, 44, 23.2982075214386)
(2027, 7, 18, 15, 44, 57.24922031164169)
(2027, 8, 17, 7, 28, 41.27115726470947)
(2027, 9, 15, 23, 3, 36.25528782606125)
(2027, 10, 15, 13, 47, 3.6615970730781555)
(2027, 11, 14, 3, 25, 52.663032710552216)
(2027, 12, 13, 16, 8, 47.910540997982025)
```
results are a few seconds off.

Where is Mars tonight?

```
using Astro, Dates

ut = DateTime(2026, 12, 9, 4, 0, 0)          # UTC
jd_ut = Dates.datetime2julian(ut)
jd_tt = jd_ut + deltaT_seconds(jd_ut) / 86400   # dynamical time

set_latitude(deg2rad(51.5074))
set_longitude(deg2rad(-0.1278))                 # east-positive: London is west

ra, dec = geocentric_planet(jd_tt, "Mars", nut_in_lon(jd_tt),
                            true_obliquity(jd_tt), days_per_second)

H = apparent_sidereal_time_greenwich(jd_ut) + longitude - ra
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
