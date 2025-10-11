# MaxFlowProblem

Moduł `maxFlow.jl` definiuje strukturę i funkcje do rozwiązywania problemu maksymalnego przepływu w grafie sieciowym.

## Struktura

### `MaxFlowProblem{T<:Real}`

Reprezentuje problem maksymalnego przepływu.

- `graph::`[NetworkGraph{T}](NetworkGraph.md) — graf sieciowy
- `source::Int` — węzeł źródłowy
- `sink::Int` — węzeł docelowy
- `max_flow::T` — wartość maksymalnego przepływu

## Funkcje

### `MaxFlowProblem{T}(source, sink)`

Tworzy nowy problem maksymalnego przepływu dla zadanych węzłów źródłowego i docelowego.

**Przykład:**
```julia
mf = MaxFlowProblem{Float64}(1, 3)
```

### `get_max_flow(problem)`

Zwraca wartość maksymalnego przepływu obliczoną dla danego problemu.

**Przykład:**
```julia
flow = get_max_flow(mf)
```

### `compute_max_flow!(problem)`

Oblicza maksymalny przepływ w grafie korzystając z algorytmu Edmonds-Karp i zapisuje wynik w polu `max_flow` struktury.

**Przykład:**
```julia
mf = MaxFlowProblem{Float64}(1, 3)
add_node!(mf.graph, 1)
add_node!(mf.graph, 2)
add_node!(mf.graph, 3)
add_edge!(mf.graph, 1, 2, 5.0, 0.0, 0.0)
add_edge!(mf.graph, 2, 3, 3.0, 0.0, 0.0)
add_edge!(mf.graph, 1, 3, 2.0, 0.0, 0.0)
maxflow = compute_max_flow!(mf)
```

---

Plik źródłowy: `src/maxFlow.jl`.