# Transformations
This section documents the implemented transformations (reductions) between optimization problems.

---

## Maximum flow → minimum cost flow

```@docs
maxFlow_to_minCostFlow(::MaxFlowProblem{T}) where T<:Real
```

---

## Shortest path → minimum cost flow

```@docs
shortestPath_to_minCostFlow(::ShortestPathProblem{T}) where T<:Real
```

---

## Assignment → minimum cost flow

```@docs
assignment_to_minCostFlow(::AssignmentProblem{T}) where T<:Real
```

---

## Maximum bipartite matching → maximum flow

```@docs
bipartiteMatching_to_maxFlow(::BipartiteCardinalityMatchingProblem{T}) where T<:Real
```

---

## Maximum weight closure → maximum flow

```@docs
maximumWeightClosure_to_maxFlow(::MaximumWeightClosureProblem{T}) where {T<:Real}
```

---

## Shortest path → assignment

```@docs
shortestPath_to_assignment(::ShortestPathProblem{T}) where {T<:Real}
```

---

## Knapsack → shortest path

```@docs
knapsack_to_shortestPath(::KnapsackProblem{T}) where {T<:Real}
```

---

## Convex cost flow → minimum cost flow

```@docs
convexCostFlow_to_minCostFlow(::ConvexCostFlowProblem{T}) where {T<:Real}
```

---

## Dynamic lot-sizing → minimum cost flow

```@docs
dynamicLotSizing_to_minCostFlow(::DynamicLotSizingProblem{T}) where {T<:Real}
```

---

## Minimum cost flow with nonzero lower bounds → minimum cost flow

```@docs
nonzeroLowerBoundsMCF_to_minCostFlow(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
```

---