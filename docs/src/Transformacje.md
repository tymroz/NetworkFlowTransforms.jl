# Transformacje
Sekcja zawiera infomacje na temat zaimplementowanych transformacji problemów optymalizacyjnych.

---

## Problem maksymalnego przepływu do problemu najtańszego przepływu

```@docs
maxFlow_to_minCostFlow(::MaxFlowProblem{T}) where T<:Real
```

---

## Problem najkrótszej ścieżki do problemu najtańszego przepływu

```@docs
shortestPath_to_minCostFlow(::ShortestPathProblem{T}) where T<:Real
```

---

## Problem przydziału do problemu najtańszego przepływu

```@docs
assignment_to_minCostFlow(::AssignmentProblem{T}) where T<:Real
```

---

## Problem maksymalnego skojarzenia w grafie dwudzielnym do problemu maksymalnego przepływ

```@docs
bipartiteMatching_to_maxFlow(::BipartiteCardinalityMatchingProblem{T}) where T<:Real
```

---

## Problem domknięcia o maksymalnej wadze do problemu maksymalnego przepływu

```@docs
maximumWeightClosure_to_maxFlow(::MaximumWeightClosureProblem{T}) where {T<:Real}
```

---

## Problem najkrótszej ścieżki do problemu przydziału

```@docs
shortestPath_to_assignment(::ShortestPathProblem{T}) where {T<:Real}
```

---

## Problem plecakowy do problemu najkrótszej ścieżki

```@docs
knapsack_to_shortestPath(::KnapsackProblem{T}) where {T<:Real}
```

---

## Problem przepływu o koszcie wypukłym do problemu najtańszego przepływu

```@docs
convexCostFlow_to_minCostFlow(::ConvexCostFlowProblem{T}) where {T<:Real}
```

---

## Problem dynamic lot-sizing do problemu najtańszego przepływu

```@docs
dynamicLotSizing_to_minCostFlow(::DynamicLotSizingProblem{T}) where {T<:Real}
```

---

## problem najtańszego przepływu z niezerowymi dolnymi ograniczeniami do problemu najtańszego przepływu

```@docs
nonzeroLowerBoundsMCF_to_minCostFlow(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
```

---