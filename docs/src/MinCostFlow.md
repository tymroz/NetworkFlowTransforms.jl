# MinCostFlowProblem

Moduł `minCostFlow.jl` definiuje strukturę i funkcje do rozwiązywania problemu minimalnego kosztu przepływu w grafie sieciowym.

## Struktura

### `MinCostFlowProblem{T<:Real}`

Reprezentuje problem minimalnego kosztu przepływu.

- `graph::`[NetworkGraph{T}](NetworkGraph.md) — graf sieciowy
- `source::Int` — węzeł źródłowy
- `sink::Int` — węzeł docelowy
- `demand::Dict{Int, T}` — słownik zapotrzebowań dla węzłów
- `min_cost::T` — minimalny koszt przepływu

## Funkcje

### `MinCostFlowProblem{T}(source, sink)`

Tworzy nowy problem minimalnego kosztu przepływu dla zadanych węzłów źródłowego i docelowego.

**Przykład:**
```julia
problem = MinCostFlowProblem{Float64}(1, 3)
```

### `set_demand!(problem, node, demand)`

Ustawia zapotrzebowanie (demand) dla danego węzła.

**Przykład:**
```julia
set_demand!(problem, 1, 5.0)  # źródło
set_demand!(problem, 3, -5.0)   # ujście
```

### `get_demand(problem, node)`

Zwraca zapotrzebowanie ustawione dla danego węzła.

**Przykład:**
```julia
d = get_demand(problem, 1)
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
set_demand!(problem, 1, 5.0)
set_demand!(problem, 3, -5.0)
compute_min_cost_flow!(problem)
mincost = get_min_cost(problem)
```

---

Plik źródłowy: `src/minCostFlow.jl`.