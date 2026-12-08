module Astro

using Dates

const DATA_DIR = joinpath(@__DIR__, "data")
# used in vsop87d.jl to load data

include("constants.jl")
include("global.jl")
include("utils.jl")
include("calendar.jl")
include("coordinates.jl")
include("dynamical.jl")
include("earth.jl")
include("equinox.jl")
include("kepler.jl")
include("moon.jl")
include("nutation.jl")
include("pluto.jl")
include("pseudoscience.jl")
include("riseset.jl")
include("sidereal.jl")
include("sun.jl")
include("vsop87d.jl")

# set default location to Royal Greenwich Observatory, London
# 51.477°N 0.0147°W
set_latitude(deg2rad(51.477))
set_longitude(deg2rad(-0.0147))
currentobliquity = 23.5
end
