using Test
using Astro

# Each file is a self-contained set of @testset blocks. A failing @test makes
# `Pkg.test()` exit non-zero, which the old hand-rolled runner never did.
@testset "Astro" begin
    include("utils_tests.jl")
    include("calendar_tests.jl")
    include("coordinates_tests.jl")
    include("dynamical_tests.jl")
    include("astronomy_tests.jl")
end
