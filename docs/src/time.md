# Time

The algorithms in this package come from Jean Meeus,
*Astronomical Algorithms* (2nd ed., 1998). You should refer
to this for all details about what is going on in the code.

## Conventions

Years 

- Astronomical numbering with a year 0 (0 = 1 BC, −1 = 2 BC). |

Months

- 1-based (January = 1), of course

Julian Day (JD)

- Fractional. A Julian day value ending in `.5` is midnight (0h).

### Time scales

Functions for **Universal time (UT)**

- `mean_sidereal_time_greenwich`, `apparent_sidereal_time_greenwich`, `local_hour_angle`, `geocentric_to_topocentric`, `date_to_jd`, `jd_to_date`, `is_dst`, `ut_to_lt`

Functions for **Dynamical time (TT/TD)**

- `nut_in_lon`, `nut_in_obl`, `nut_in_ra`, `obliquity`, `obliquity_high`, `true_obliquity`, `sun_dimension3`, `vsop87d_dimension`, `vsop_to_fk5`, `geocentric_planet`, `moon_dimension3`

Convert with `deltaT_seconds`.

```julia
jd_ut = date_to_jd(2026, 8, 12, 16, 0, 0)
jd_tt = jd_ut + deltaT_seconds(jd_ut) / 86400   # UT -> dynamical time
```

| Function | Job |
| ---- | --- |
| `dt_to_ut` | dynamical → UT |
| `tdt_to_bdt` | terrestrial → barycentric dynamical |
| `cal_to_jd`, `jd_to_cal` | calendar date ↔ JD |

## Sidereal time and hour angle

These functions are in `src/sidereal.jl`. Sidereal time connects right
ascension (fixed to the stars) to hour angle (fixed to the observer).

### `mean_sidereal_time_greenwich(jd)` → radians

Mean sidereal time at Greenwich [Meeus-1998: equation 12.4]. Exported. `jd`
must be **UT**. The result is in `[0, 2π)`, where 2π is 24 sidereal hours.

```julia
using Dates
mean_sidereal_time_greenwich(Dates.datetime2julian(DateTime(1987, 4, 10))) |>
    radianstime_to_fday |> fday_to_hms
# => (13, 10, 46.37)      # Meeus example 12.a: 13h 10m 46.3668s
```

### `apparent_sidereal_time_greenwich(jd)` → radians

Mean sidereal time plus the equation of the equinoxes (`nut_in_ra`).
Exported. `jd` must be **UT**. Use this for apparent positions.


## Time-scale conversions

These functions are in `src/dynamical.jl` (all exported) and `src/calendar.jl`.

### `deltaT_seconds(jd)` → seconds

ΔT = TT − UT in seconds [Meeus-1998: chapter 10]. `jd` is a Julian Day number.
From 1620 to 2027 the value is interpolated linearly from a table of observed
and predicted values (about 69 s in 2026). Outside that range polynomial
formulas are used, which become unreliable far from the present.

### `dt_to_ut(jd)` → JD

Convert a Julian Day from dynamical time to UT (`jd − ΔT/86400`).

There is no `ut_to_dt` function. To go the other way use:

```julia
jd_tt = jd_ut + deltaT_seconds(jd_ut) / 86400
```

### `tdt_to_bdt(tt, jd)` → JD

Convert terrestrial dynamical time to barycentric dynamical time by adding the
periodic relativistic term (a few milliseconds).

### `jd_to_jcent(jd)` → Julian centuries

Julian centuries since J2000.0: `(jd − 2451545.0) / 36525`. Exported. This is
the time variable `T` used by most series in the package.

---

## Calendar and date conversions

These functions are in `src/calendar.jl`. Most take a final argument
`gregorian = true`. Pass `false` to use the Julian calendar. Dates before
15 October 1582 are normally Julian-calendar dates.

### Calendar date ↔ Julian Day

#### `cal_to_jd(yr, mo, day, gregorian=true)` → JD

Convert a calendar date to a Julian Day [Meeus-1998: chapter 7]. `day` may be
fractional. An integer day returns the JD of **0h UT** (a value ending in
`.5`). `cal_to_jd_m` is Meeus's own formulation and gives the same results.

```julia
cal_to_jd(2000, 1, 1)         # => 2451544.5
cal_to_jd(1957, 10, 4.81)     # => 2436116.31     (Meeus example 7.a)
```

#### `jd_to_cal(jd, gregorian=true)` → `(year, month, day)`

The inverse. The returned `day` is a **fractional** `Float64`.

```julia
jd_to_cal(2436116.31)         # => (1957, 10, 4.81)
```

#### `date_to_jd(yr, mo, d, h, m, s, gregorian=true)` → JD

Convenience wrapper that adds the time of day (`hms_to_fday`) to `cal_to_jd`.

#### `jd_to_date(jd, gregorian=true)` → `(year, month, day, hour, minute, second)`

The inverse of `date_to_jd`. `day`, `hour` and `minute` are integers. `second`
is floating point.

Neither function applies daylight saving time or any time zone. Whatever you
put in, you get out.

### Day of year and day of week

| Function | Result |
|---|---|
| `cal_to_day_of_year(yr, mo, dy, gregorian=true)` | day number, 1 = 1 January [Meeus-1998: 7.1]. |
| `day_of_year_to_cal(yr, N, gregorian=true)` | `(month, day)` for day number `N`. |
| `jd_to_day_of_week(jd)` | 0 = Sunday … 6 = Saturday. Pass the JD of 0h UT. |
| `is_leap_year(yr, gregorian=true)` | `true` or `false`. |

The `gregorian` flag of `cal_to_day_of_year` is currently ignored: it always
applies the Gregorian leap-year rule.

```julia
cal_to_day_of_year(1978, 11, 14)            # => 318   (Meeus 7.b)
cal_to_day_of_year(1988, 4, 22)             # => 113
day_of_year_to_cal(1978, 318)               # => (11, 14)
jd_to_day_of_week(cal_to_jd(1954, 6, 30))   # => 3  (Wednesday)
```

### Time zones and display

Time-zone settings live in `src/global.jl`: `standard_timezone_name`,
`standard_timezone_offset`, `daylight_timezone_name` and
`daylight_timezone_offset`. The defaults are CET/CEST. An offset is the amount
**in hours subtracted from UT**, so zones east of Greenwich are **negative**
(CET is −1). The comment in `global.jl` calls these "fractional days", but the
code divides by 24, so hours are what it expects.

#### `is_dst(jd::Float64)` → `Bool`

`true` if `jd` (UT) falls within the European daylight saving period (01:00 UT
on the last Sunday of March to 01:00 UT on the last Sunday of October). The
argument must be a `Float64`, not an integer.

#### `ut_to_lt(jd)` → `(jd_local, zone_name)`

Convert UT to local time using the settings above, with the daylight saving
offset when `is_dst(jd)` is true.

```julia
ut_to_lt(2460000.0)     # with default CET settings: (jd + 1/24, "CET ")
```

#### `lt_to_str(jd, zone="", level="second")` → `String`

Format a JD as text. `level` is `"second"`, `"minute"` or `"day"`. Despite
the `zone` parameter, no zone conversion is done. The output looks like
`"Tue, 08 Dec 2026 12:34:56"`: abbreviated weekday, day, month name and year.

### Other calendars

| Function | Purpose |
|---|---|
| `easter(yr, gregorian=true)` | `(month, day)` of Western Easter. |
| `pesach(yr, gregorian=true)` | `(month, day)` of Jewish Passover (15 Nisan) in Christian-era year `yr`. Valid for Gregorian 1583–3429. |
| `jewish_new_year(yr)` | `(year, month, day)` Gregorian date of 1 Tishri of the **Jewish** year `yr` (for example `5785`). |
| `moslem_to_christian(h, m, d)` | Islamic date → Christian calendar `(year, month, day)`. |
| `christian_to_moslem(X, M, D, gregorian=true)` | Christian date → Islamic `(year, month, day)`. |

```julia
jewish_new_year(5785)          # => (2024, 10, 3)
```

Note that `pesach` takes a **Christian-era** year while `jewish_new_year` takes a
**Jewish** year. The Islamic conversions give meaningless results before
16 July 622.

## Angle and time-unit conversions

These functions are in `src/utils.jl`. All are exported. The first group works
in **degrees**, the second in fractions of a day.

### Degrees ↔ components

#### `d_to_dms(x)` → `(deg, min, sec)`

Decimal degrees to degrees, minutes and seconds. Degrees and minutes are
integers, seconds a float. For negative input the sign is carried by the first
non-zero component:

```julia
d_to_dms(23.4392911)    # ≈ (23, 26, 21.448)
d_to_dms(-0.5)          # => (0, -30, 0.0)
```

#### `dms_to_d(deg, minute, second)` → degrees

The inverse. If any component is negative the result is negative.

```julia
dms_to_d(23, 26, 21.448)    # => 23.4392911
dms_to_d(0, -30, 0)         # => -0.5
```

#### `hangle_to_dec_deg(hour, minute, second)` → degrees

Convert hours, minutes and seconds of time to degrees (×15). The result is
wrapped into **`[0, 360)`**, so negative input wraps rather than staying
negative.

```julia
hangle_to_dec_deg(6, 0, 0)     # => 90.0
```

### Time of day ↔ fractional day

| Function | Conversion |
|---|---|
| `fday_to_hms(day)` | fraction of a day (0–1) → `(hour, minute, second)`. Hour and minute are integers. Second is a float. |
| `hms_to_fday(hr, mn, sec)` | `(hour, minute, second)` → fraction of a day. |
| `radianstime_to_fday(tr)` | a time of day expressed in radians (2π = 24 h) → fraction of a day. |

```julia
fday_to_hms(0.75)          # => (18, 0, 0.0)
hms_to_fday(18, 0, 0)      # => 0.75
radianstime_to_fday(pi)    # => 0.5
```

### `diff_angle(a, b)` → radians

The signed difference `b − a`, taking the shortest way round the circle. The
result is in `(−π, π]`. Use it to compare angles that straddle 0.

```julia
rad2deg(diff_angle(deg2rad(359), deg2rad(1)))    # ≈ 2.0
rad2deg(diff_angle(deg2rad(1), deg2rad(359)))    # ≈ -2.0
```

### Constants

Useful constants include: 

- `seconds_per_day`,
- `days_per_second`, 
- `minutes_per_day`, 
- `days_per_minute`, 
- `km_per_au` (149 597 870),

