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

### `add_node!(graph::NetworkGraph{T}, node_id::Int) where {T<:Real}`
Dodaje nowy węzeł do grafu.

**Przykład:**
```julia
add_node!(g, 1)
```

### `add_edge!(graph::NetworkGraph{T}, from::Int, to::Int, capacity::T, cost::T = zero(T), flow::T = zero(T)) where {T<:Real}`
Dodaje nową krawędź do grafu.

**Przykład:**
```julia
eid = add_edge!(g, 1, 2, 10.0, 5.0, 0.0)
```

### `remove_edge!(graph::NetworkGraph{T}, edge_id::Int) where {T<:Real}`
Usuwa krawędź o podanym identyfikatorze.

**Przykład:**
```julia
remove_edge!(g, 1)
```

### `outgoing_edges(graph::NetworkGraph{T}, node::Int) where {T<:Real}`
Zwraca listę wychodzących krawędzi z danego węzła.

**Przykład:**
```julia
edges = outgoing_edges(g, 1)
```

### `incoming_edges(graph::NetworkGraph{T}, node::Int) where {T<:Real}`
Zwraca listę wchodzących krawędzi do danego węzła.

**Przykład**
```julia
edges = incoming_edges(g, 2)
```

### `print_edges_with_flow(graph::NetworkGraph{T}) where {T<:Real}`
Drukuje na standardowym wyjściu listę krawędzi wraz z ich pojemnościami, kosztem i obecnym przepływem

**Przykład**
```julia
print_edges_with_flow(mcf.graph)
```

---

Plik źródłowy: `src/networkGraph.jl`.