# Transformacje
Sekcja zawiera infomacje na temat zaimplementowanych transformacji problemów optymalizacyjnych.

---

## Problem Maksymalnego Przepływu do Problemu Przepływu o Minimalnym Koszcie

```@docs
maxFlow_to_minCostFlow(::MaxFlowProblem{T}) where T<:Real
```

---

## Problem Najkrótszej Ścieżki do Problemu Przepływu o Minimalnym Koszcie

```@docs
shortestPath_to_minCostFlow(::ShortestPathProblem{T}) where T<:Real
```

---

## Problem Dopasowania o Minimalnym Koszcie do Problemu Przepływu o Minimalnym Koszcie

```@docs
assignment_to_minCostFlow(::AssignmentProblem{T}) where T<:Real
```

---

## Problem Maksymalnego Skojarzenia w Grafie Dwudzielnym do Problemu Maksymalnego Przepływu

```@docs
bipartiteMatching_to_maxFlow(::BipartiteCardinalityMatchingProblem{T}) where T<:Real
```

---

## Problem Zamknięcia o Maksymalnej Wadze do Problemu Maksymalnego Przepływu

```@docs
maximumWeightClosure_to_maxFlow(::MaximumWeightClosureProblem{T}) where {T<:Real}
```

---

## Problem Najkrótszej Ścieżki do Problemu Dopasowania o Minimalnym Koszcie

```@docs
shortestPath_to_assignment(::ShortestPathProblem{T}) where {T<:Real}
```

---

## Problem Plecakowy do Problemu Najkrótszej Ścieżki

```@docs
knapsack_to_shortestPath(::KnapsackProblem{T}) where {T<:Real}
```