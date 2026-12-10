export
    object_rts_low

"""
    object_rts_low(jd, ra, decl, h0)

Compute rise, set, and transit times with low accuracy.

Requires equatorial coordinates for the object in question for today at 0hr UT.

Return the Julian Days of the rise/transit/set times of an object.

Parameters:
    jd      : Julian Day number of the day in question, at 0 hr UT
    raList  : right ascension value, in radians, for jd
    decList : declination value, in radians, for jd
    h0      : the standard altitude in radians; the 'standard' altitude is
              deg2rad(-0.5667) for stars/planets, deg2rad(-0.8333) for the sun
    rise/set: boolean flag to calculate Rise (true) or Set (false)

Returns:
    either:
        (rise, transit, set) tuple or 
        :circumpolar or
        :never_rises  

This is the low accuracy part of Meeus' method from chapter 15.

TODO The high accuracy interpolation routine is still to be written.
"""
function object_rts_low(jd, ra, decl, h0)
    global seconds_per_day
    latitude = get_latitude()
    longitude = get_longitude()
    THETA0 = mean_sidereal_time_greenwich(jd)
    deltaT_days = deltaT_seconds(jd) / seconds_per_day
    cosH0 = (sin(h0) - sin(latitude) * sin(decl)) / (cos(latitude) * cos(decl))

    # TODO object_rts_low: return some indicator when the
    # object is circumpolar or always below the horizon.

    cosH0 < -1.0 && return :circumpolar
    cosH0 >  1.0 && return :never_rises

    H0 = acos(cosH0)
    # transit
    m0 = (ra - longitude - THETA0) / 2pi
    # must be between 0 and 1
    # rise
    m0 = mod(m0, 1)
    m1 = mod(m0 - (H0 / 2pi),1)
    # set
    m2 = mod(m0 + (H0 / 2pi),1)
    return(m1, m0, m2)
end

