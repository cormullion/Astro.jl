using Astro, Test

const TEST_FILES = [
    "calendar-tests.jl", "coordinates-test.jl", "dynamical-tests.jl",
    "earth-tests.jl", "equinox-tests.jl", "kepler-tests.jl", "moon-tests.jl",
    "nutation-tests.jl", "planet-tests.jl", "pluto-tests.jl",
    "riseset-tests.jl", "sidereal-tests.jl", "sun-tests.jl", "utils-tests.jl",
]

@testset "Astro" begin
    for f in TEST_FILES
        @testset "$f" begin
            include(f)
        end
    end
end
