export
    ecl_to_equ,
    equ_to_ecl,
    equ_to_horiz,
    geocentric_to_topocentric

"""
    ecl_to_equ(long, lat, obliquity)

Convert ecliptic to equatorial coordinates.

[Meeus-1998: equations 13.3, 13.4]

Parameters

-    long : ecliptic longitude in radians
-    lat : ecliptic latitude in radians
-    obliquity : obliquity of the ecliptic in radians

Returns

- Right ascension in radians (2π is 24 hours)
- Declination in radians
"""
function ecl_to_equ(long, lat, obliquity)
    cose = cos(obliquity)
    sine = sin(obliquity)
    sinl = sin(long)
    x = cos(long)
    y = sinl * cose - tan(lat) * sine
    alpha1 = atan(y, x)
    ra = mod2pi(alpha1)
    # convert to hours
    declin = asin(sin(lat) * cose + cos(lat) * sine * sinl)
    return (ra, declin)
end

"""
    equ_to_horiz(H, decl)

Convert equatorial to horizontal coordinates.

[Meeus-1998: equations 13.5, 13.6]

The function returns azimuth from north, clockwise through
east (0° = N, 90° = E, 180° = S, 270° = W).

Parameters:
    H : hour angle in radians
    decl : declination in radians

Returns:
    azimuth in radians
    altitude in radians
"""
function equ_to_horiz(H, decl)
    latitude = get_latitude()
    cosH = cos(H)
    sinLat = sin(latitude)
    cosLat = cos(latitude)
    alt = asin((sinLat * sin(decl)) + (cosLat * cos(decl) * cosH))

    # atan(y,x)... not the other way round!
    azi = atan((-1 * cos(decl)) * cosLat * sin(H), sin(decl) - (sinLat * sin(alt)))

    # Duffett-Smith says if azi positive, true azimuth is (360 - azi)
    if sin(H) > 0
        azi = mod2pi(azi)
    end

    #  if H is exactly 0.0 the result can be `−π` instead
    #of `π` (a signed-zero effect in the underlying `atan`)
    # we want `[0, 2π)`...

    if isapprox(H, 0.0, atol=1e-6)
        azi = mod2pi(azi)
    end 

    return (azi, alt)
end

"""
    equ_to_ecl(ra, declin, obliquity)

Convert equatorial to ecliptic coordinates.

[Meeus-1998: equations 13.1, 13.2]

Parameters:
    ra : right accension radians
    declin : declination in radians
    obliquity : obliquity of the ecliptic in radians

Returns:
    ecliptic longitude in radians
    ecliptic latitude in radians
"""
function equ_to_ecl(ra, declin, obliquity)
    cose = cos(obliquity)
    sine = sin(obliquity)
    sina = sin(ra)
    long = mod2pi(atan(sina * cose + tan(declin) * sine, cos(ra)))
    # lat = mod2pi(asin(sin(declin) * cose - cos(declin) * sine * sina))
    lat = asin(sin(declin) * cose - cos(declin) * sine * sina)   # no mod2pi
    return (long, lat)
end


"""
    geocentric_to_topocentric(phi, H, L, ra, decl, d, jd)

Convert geocentric to topocentric coordinates.

[Meeus-1998: equations 40.2, 40.3]

Parameters:

    phi is the observer's geographic latitude (rad), 
    L is the longitude (radians, east positive)
    ra is in radians
    H : observer's altitude (above sea level) in meters
    decl : body declination in radians
    d : body distance (in AU)
    jd : Julian date

Returns:
    topocentric right ascension in radians
    topocentric declination in radians
"""
function geocentric_to_topocentric(phi, H, L, ra, decl, d, jd)
    sinparallax = sin(deg2rad(8.794 / 3600)) / d
    ha = mod2pi(apparent_sidereal_time_greenwich(jd) + L - ra)   # ra in radians.
    p1, psinp1, pcosp1 = geographical_to_geocentric_lat(phi, H)
    tmp = cos(decl) - pcosp1 * sinparallax * cos(ha)
    da = atan(-pcosp1 * sinparallax * sin(ha), tmp)
    tdecl = atan((sin(decl) - psinp1 * sinparallax) * cos(da), tmp)
    return (ra + da, tdecl)
end
