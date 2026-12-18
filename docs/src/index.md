# NetworkFlowTransforms.jl

A Julia library for modeling and solving classical discrete optimization problems and for transforming them into network flow problems. It provides a uniform interface for building problem instances, solving them directly, and reducing one problem to another (e.g. maximum flow → minimum cost flow, knapsack → shortest path).

## Features

The library implements data structures and solvers for the following problems:

- **Minimum cost flow** — the classical MCF problem with linear costs
- **Convex cost flow** — MCF with convex edge cost functions (capacity scaling)
- **Minimum cost flow with nonzero lower bounds** — MCF with lower bounds on edge flows
- **Maximum flow** — Edmonds-Karp algorithm
- **Shortest path** — Dijkstra / Bellman-Ford in directed graphs
- **Assignment** — optimal one-to-one assignment (Hungarian algorithm)
- **Maximum bipartite matching** — maximum cardinality matching
- **Maximum weight closure** — with a reduction to maximum flow
- **0-1 knapsack** — dynamic programming
- **Dynamic lot-sizing** — production and inventory planning

Every problem can be built with a small set of constructor and setter functions and solved with a single call.

## Dependencies

| Package | Purpose |
|---------|---------|
| `Graphs.jl` | Directed graph representation |
| `GraphsFlows.jl` | Maximum flow and minimum cost flow algorithms |
| `GraphsMatching.jl` | Bipartite matching |
| `Assignment.jl` | Assignment problem (Hungarian algorithm) |
| `Knapsacks.jl` | Knapsack problem (dynamic programming) |
| `JuMP` | Linear programming modeling |
| `GLPK` | LP / MIP solver |
| `DataStructures.jl` | Priority queues and other data structures |

## Installation

The package is not registered in the General registry. Install it directly from GitHub:

```julia
using Pkg
Pkg.add(url="https://github.com/tymroz/NetworkFlowTransforms.jl")
```

or from a local clone:

```julia
using Pkg
Pkg.develop(path="/path/to/NetworkFlowTransforms.jl")
```

## Quick start

```julia
using NetworkFlowTransforms

# Minimum cost flow: send 10 units from node 1 to node 4
problem = MinCostFlowProblem{Float64}(4)
add_edge_mcf!(problem, 1, 2, 10.0, 2.0)   # tail, head, capacity, unit cost
add_edge_mcf!(problem, 1, 3, 10.0, 3.0)
add_edge_mcf!(problem, 2, 4, 10.0, 1.0)
add_edge_mcf!(problem, 3, 4, 10.0, 1.0)
set_node_demand!(problem, 1, -10.0)
set_node_demand!(problem, 4, 10.0)

cost, flow = compute_min_cost_flow!(problem, 1, 4)
```

## Documentation overview

- **[Problems](problems.md)** — data structures and helper functions for every supported problem
- **[Transformations](transformations.md)** — reductions between optimization problems and network flow problems
