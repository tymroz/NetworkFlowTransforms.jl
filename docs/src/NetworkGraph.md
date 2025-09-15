# NetworkGraph

Moduł `networkGraph.jl` definiuje struktury i funkcje do reprezentacji oraz obsługi grafów.

## Struktury

### `NetworkEdge{T<:Real}`
Reprezentuje krawędź w grafie sieciowym.

- `from::Int` — numer węzła początkowego
- `to::Int` — numer węzła końcowego
- `capacity::T` — pojemność krawędzi
- `cost::T` — koszt jednostkowy przepływu
- `flow::T` — aktualny przepływ
- `id::Int` — unikalny identyfikator krawędzi

**Przykład użycia:**
```julia
edge = NetworkEdge(1, 2, 10.0, 5.0, 0.0, 1)
```

### `NetworkGraph{T<:Real}`
Reprezentuje graf sieciowy.

- `nodes::Vector{Int}` — lista węzłów
- `edges::Vector{NetworkEdge{T}}` — lista krawędzi
- `adjacency_list::Dict{Int, Vector{Int}}` — lista sąsiedztwa (wychodzące krawędzie)
- `reverse_adjacency::Dict{Int, Vector{Int}}` — lista odwrotnego sąsiedztwa (wchodzące krawędzie)
- `node_count::Int` — liczba węzłów
- `edge_count::Int` — liczba krawędzi

## Funkcje

### `NetworkGraph{T}()`
Tworzy pusty graf sieciowy typu `T`.

**Przykład:**
```julia
g = NetworkGraph{Float64}()
```

### `add_node!(graph, node_id)`
Dodaje nowy węzeł do grafu.

**Przykład:**
```julia
add_node!(g, 1)
```

### `add_edge!(graph, from, to, capacity, cost, flow)`
Dodaje nową krawędź do grafu.

**Przykład:**
```julia
eid = add_edge!(g, 1, 2, 10.0, 5.0, 0.0)
```

### `remove_edge!(graph, edge_id)`
Usuwa krawędź o podanym identyfikatorze.

**Przykład:**
```julia
remove_edge!(g, 1)
```

### `outgoing_edges(graph, node)`
Zwraca listę wychodzących krawędzi z danego węzła.

**Przykład:**
```julia
edges = outgoing_edges(g, 1)
```

### `incoming_edges(graph, node)`
Zwraca listę wchodzących krawędzi do danego węzła.

**Przykład**
```julia
edges = incoming_edges(g, 2)
```