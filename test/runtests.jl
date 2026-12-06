using Test
using Astro
using Aqua

@testset "Astro" begin
    Aqua.test_all(Astro)
    include("utils_tests.jl")
    include("calendar_tests.jl")
    include("coordinates_tests.jl")
    include("dynamical_tests.jl")
    include("astronomy_tests.jl")
end
