using Documenter
using NetworkFlowTransforms

makedocs(
    sitename = "NetworkFlowTransforms.jl",
    authors = "Tymoteusz Rozmiarek",
    modules = [NetworkFlowTransforms],
    repo = Remotes.GitHub("tymroz", "NetworkFlowTransforms.jl"),
    format = Documenter.HTML(
        prettyurls = get(ENV, "CI", "false") == "true",
        canonical = "https://tymroz.github.io/NetworkFlowTransforms.jl",
    ),
    pages = [
        "Home" => "index.md",
        "Problems" => "problems.md",
        "Transformations" => "transformations.md",
    ],
)

deploydocs(
    repo = "github.com/tymroz/NetworkFlowTransforms.jl.git",
    devbranch = "master",
    push_preview = false,
)
