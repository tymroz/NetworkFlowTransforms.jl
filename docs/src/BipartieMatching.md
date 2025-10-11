
# BipartieMatchingProblem

Moduł `bipartieMatching.jl` definiuje strukturę i funkcje do rozwiązywania problemu dopasowania w grafie dwudzielnym.

## Struktura

### `BipartieMatchingProblem{T<:Real}`

Reprezentuje problem dopasowania w grafie dwudzielnym.

- `graph::`[NetworkGraph{T}](NetworkGraph.md) — graf sieciowy zawierający węzły i krawędzie
- `left_partition::Vector{Int}` — wektor identyfikatorów węzłów należących do lewej części (partycji)
- `right_partition::Vector{Int}` — wektor identyfikatorów węzłów należących do prawej części (partycji)
- `matching::Dict{Int, Int}` — słownik reprezentujący dopasowanie; klucz to węzeł z lewej partycji, wartość to przypisany węzeł z prawej
- `max_matching_size::Int` — rozmiar maksymalnego dopasowania

## Funkcje

### `BipartieMatchingProblem{T}(left_partition, right_partition)`

Tworzy nowy problem dopasowania dwudzielnego z podanymi partiami.

**Przykład**:
```julia
problem = BipartieMatchingProblem{Float64}([1,2], [3,4])
```

### `add_node_to_left!(problem, node_id)`

Dodaje węzeł do lewej partycji i rejestruje go w grafie (jeśli jeszcze nie istnieje).

**Przykład**:
```julia
add_node_to_left!(problem, 1)
```

### `add_node_to_right!(problem, node_id)`

Dodaje węzeł do prawej partycji i rejestruje go w grafie (jeśli jeszcze nie istnieje).

**Przykład**:
```julia
add_node_to_right!(problem, 7)
```

### `add_edge_between_partitions!(problem, from, to, capacity = one(T))`

Dodaje krawędź skierowaną od węzła `from` (z lewej partycji) do węzła `to` (z prawej partycji) z zadaną pojemnością.
Zostanie rzucony `ArgumentError` gdy `from` nie należy do lewej partycji lub `to` nie należy do prawej.

Przykład:
```julia
add_edge_between_partitions!(problem, 1, 3, 1.0)
```

### `compute_matching!(problem)`

Oblicza maksymalne dopasowanie w grafie dwudzielnym. Implementacja używa algorytmu Hopcroft–Karp.
Po wykonaniu pola `matching` i `max_matching_size` zostaną zaktualizowane.

Przykład użycia kompletnie:
```julia
# utwórz problem z dwiema partiami
problem = BipartieMatchingProblem{Float64}([], [])

# dodaj węzły do partii
add_node_to_left!(problem, 1)
add_node_to_left!(problem, 2)
add_node_to_right!(problem, 3)
add_node_to_right!(problem, 4)

# dodaj krawędzie między partycjami
add_edge_between_partitions!(problem, 1, 3)
add_edge_between_partitions!(problem, 1, 4)
add_edge_between_partitions!(problem, 2, 3)

# oblicz maksymalne dopasowanie
compute_matching!(problem)

# odczytaj wynik
matching = get_matching(problem)            # Dict{Int,Int}
size = get_max_matching_size(problem)       # Int
```

### `get_matching(problem)`

Zwraca słownik dopasowania `Dict{Int,Int}` (mapowanie z lewej partycji na prawą).

**Przykład**:
```julia
matching = get_matching(problem) 
```

### `get_max_matching_size(problem)`

Zwraca rozmiar maksymalnego dopasowania (liczbę par) jako `Int`.

**Przykład**:
```julia
size = get_max_matching_size(problem)
```

---

Plik źródłowy: `src/bipartieMatching.jl`.
