# ShortestPathProblem

Moduł `shortestPath.jl` definiuje strukturę i funkcje do rozwiązywania problemu najkrótszej ścieżki w grafie sieciowym.

## Struktura

### `ShortestPathProblem{T<:Real}`

Reprezentuje problem najkrótszej ścieżki.

- `graph::`[NetworkGraph{T}](NetworkGraph.md) — graf sieciowy
- `source::Int` — węzeł początkowy
- `target::Int` — węzeł docelowy
- `distance::Vector{T}` — wektor odległości od źródła do każdego węzła
- `previous::Vector{Int}` — wektor poprzedników na najkrótszej ścieżce

## Funkcje

### `ShortestPathProblem{T}(source, target)`

Tworzy nowy problem najkrótszej ścieżki dla zadanych węzłów początkowego i docelowego.

**Przykład:**
```julia
problem = ShortestPathProblem{Float64}(1, 3)
```

### `get_distance(problem)`

Zwraca długość najkrótszej ścieżki od źródła do celu obliczoną dla danego problemu.

**Przykład:**
```julia
distance = get_distance(problem)
```

### `compute_shortest_path!(problem)`

Oblicza najkrótszą ścieżkę w grafie korzystając z algorytmu Dijkstry i zapisuje wynik w polu `distance` struktury.

**Przykład:**
```julia
g = problem.graph
add_edge!(g, 1, 2, 1.0, 2.0)
add_edge!(g, 2, 3, 1.0, 3.0)
compute_shortest_path!(problem)
dist = get_distance(problem)
```

---

Plik źródłowy: `src/shortestPath.jl`.