# NetworkFlowTransforms.jl

[![Tests](https://github.com/tymroz/NetworkFlowTransforms.jl/actions/workflows/Runtests.yml/badge.svg)](https://github.com/tymroz/NetworkFlowTransforms.jl/actions/workflows/Runtests.yml)
[![Docs](https://github.com/tymroz/NetworkFlowTransforms.jl/actions/workflows/Documentation.yml/badge.svg)](https://github.com/tymroz/NetworkFlowTransforms.jl/actions/workflows/Documentation.yml)
[![Documentation](https://img.shields.io/badge/docs-dev-blue.svg)](https://tymroz.github.io/NetworkFlowTransforms.jl/dev/)

NetworkFlowTransforms.jl is a Julia library for modeling and solving classical discrete optimization problems — maximum flow, minimum cost flow, convex cost flow, shortest path, assignment, bipartite matching, maximum weight closure, knapsack and dynamic lot-sizing — through a single, consistent API. Its main focus is on **transformations between problems**: each supported problem can be reduced to an equivalent network flow problem (e.g. maximum flow → minimum cost flow, knapsack → shortest path), which makes the library useful both as a solver toolkit and as a teaching aid for network flow theory. The project was developed as part of an engineering (B.Sc.) thesis.

## Installation

The package is not registered in the General registry, so install it directly from GitHub (Julia 1.11 or newer):

```julia
using Pkg
Pkg.add(url="https://github.com/tymroz/NetworkFlowTransforms.jl")
```

To work on the source code instead:

```bash
git clone https://github.com/tymroz/NetworkFlowTransforms.jl
cd NetworkFlowTransforms.jl
julia --project -e 'using Pkg; Pkg.instantiate(); Pkg.test()'
```

## Usage

Build a problem, solve it directly, or transform it into another problem and solve that one:

```julia
using NetworkFlowTransforms

# Maximum flow on a 4-node network
problem = MaxFlowProblem{Float64}(4)
add_edge_mf!(problem, 1, 2, 10.0)   # tail, head, capacity
add_edge_mf!(problem, 1, 3, 5.0)
add_edge_mf!(problem, 2, 4, 4.0)
add_edge_mf!(problem, 3, 4, 8.0)
set_source!(problem, 1)
set_sink!(problem, 4)

max_flow, flow = compute_max_flow!(problem)          # max_flow == 9.0

# The same instance as a minimum cost flow problem
mcf = maxFlow_to_minCostFlow(problem)
cost, mcf_flow = compute_min_cost_flow!(mcf, 1, 4)   # cost == -9.0 (= -max_flow)

# 0-1 knapsack
knp = KnapsackProblem{Int}(3, 5)                     # 3 items, capacity 5
set_utilities!(knp, [3, 4, 5])
set_weights!(knp, [2, 3, 4])
value, selected = compute_knapsack!(knp)             # (7, [1, 2])
```

Available transformations:

| Function | Reduction |
|----------|-----------|
| `maxFlow_to_minCostFlow` | maximum flow → minimum cost flow |
| `shortestPath_to_minCostFlow` | shortest path → minimum cost flow |
| `assignment_to_minCostFlow` | assignment → minimum cost flow |
| `convexCostFlow_to_minCostFlow` | convex cost flow → minimum cost flow |
| `dynamicLotSizing_to_minCostFlow` | dynamic lot-sizing → minimum cost flow |
| `nonzeroLowerBoundsMCF_to_minCostFlow` | MCF with lower bounds → minimum cost flow |
| `bipartiteMatching_to_maxFlow` | bipartite matching → maximum flow |
| `maximumWeightClosure_to_maxFlow` | maximum weight closure → maximum flow |
| `shortestPath_to_assignment` | shortest path → assignment |
| `knapsack_to_shortestPath` | knapsack → shortest path |

See the [documentation](https://tymroz.github.io/NetworkFlowTransforms.jl/dev/) for the full API reference and more examples.
