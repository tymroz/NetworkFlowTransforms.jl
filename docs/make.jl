using Documenter
using NetworkFlowTransforms

makedocs(
    sitename = "NetworkFlowTransforms",
    format = Documenter.HTML(),
    modules = [NetworkFlowTransforms],
    remotes = nothing
)

# Documenter can also automatically deploy documentation to gh-pages.
# See "Hosting Documentation" and deploydocs() in the Documenter manual
# for more information.
# deploydocs(
#     repo = "github.com/tymroz/NetworkFlowTransforms.jl.git"
# )
