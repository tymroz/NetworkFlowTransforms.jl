# MinCostFlowProblem

Moduł `minCostFlow.jl` definiuje strukturę i funkcje do rozwiązywania problemu minimalnego kosztu przepływu w grafie sieciowym.

## Struktura

### `MinCostFlowProblem{T<:Real}`

Reprezentuje problem minimalnego kosztu przepływu.

- `graph::`[NetworkGraph{T}](NetworkGraph.md) — graf sieciowy
- `source::Int` — węzeł źródłowy
- `sink::Int` — węzeł docelowy
- `demand::T` — żądany przepływ
- `min_cost::T` — minimalny koszt przepływu

## Funkcje

### `MinCostFlowProblem{T}(source, sink, demand)`

Tworzy nowy problem minimalnego kosztu przepływu dla zadanych węzłów źródłowego, docelowego i żądanego przepływu.

**Przykład:**
```julia
problem = MinCostFlowProblem{Float64}(1, 3, 5.0)
```

### `get_min_cost(problem)`

Zwraca wartość minimalnego kosztu przepływu obliczoną dla danego problemu.

**Przykład:**
```julia
cost = get_min_cost(problem)
```

### `compute_min_cost_flow!(problem)`

Oblicza minimalny koszt przepływu w grafie korzystając z programowania liniowego i zapisuje wynik w polu `min_cost` struktury.

**Przykład:**
```julia
g = problem.graph
add_edge!(g, 1, 2, 10.0, 2.0)
add_edge!(g, 2, 3, 10.0, 3.0)
compute_min_cost_flow!(problem)
mincost = get_min_cost(problem)
```