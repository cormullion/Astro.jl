using Documenter
using DocumenterTools: Themes
using DocumenterLandingPage
using DocumenterCodeBlocks
using Astro

# Setup for doctests in docstrings
DocMeta.setdocmeta!(Astro, :DocTestSetup, :(using Astro))

println("Starting makedocs")

makedocs(
    modules  = [Astro],
    sitename = "Astro",
    plugins = [
        LandingPage(),
        CodeBlocks()
        ],
    warnonly = true,
    format   = Documenter.HTML(
        size_threshold = nothing,
        prettyurls = get(ENV, "CI", nothing) == "true",
        assets = ["assets/astro-docs.css"],
        collapselevel = 2,
    ),
    pages = [
        "Introduction" => "index.md",
        "Sun and Moon" => "basicsunmoon.md",
        "Coordinates"  => "coordinates.md",
        "Time"         => "time.md",
        "Planets"      => "planets.md",
        "Pitfalls"     => "pitfalls.md",
        "Index"        => "functionindex.md"
    ],
)

println("Finished makedocs")

repo = "github.com/cormullion/Astro.jl.git"
withenv("GITHUB_REPOSITORY" => repo) do
    deploydocs(
        repo = repo,
        target = "build",
        devbranch = "master", 
        push_preview = true,
        forcepush = true,
    )
end
