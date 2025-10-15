
# MaximumWeightClosure

Moduł `maximumWeightClosure.jl` definiuje strukturę i funkcje do rozwiązywania problemu maksymalnego podzbioru zamkniętego (maximum weight closure) w acyklicznym grafie skierowanym z wagami na wierzchołkach.

## Struktura

### `MaxWeightClosureProblem{T<:Real}`

Reprezentuje problem maksymalnego zamknięcia ważonego.

- `graph::NetworkGraph{T}` — graf skierowany reprezentowany przez moduł `networkGraph.jl`.
- `weights::Dict{Int, T}` — mapowanie identyfikatorów wierzchołków na ich wagi.
- `sum_of_all_positive_weights::T` — suma wszystkich dodatnich wag.
- `max_closure_weight::T` — łączna waga znalezionego maksimum zamknięcia .
- `max_closure::Vector{Int}` — posortowana lista wierzchołków w maksymalnym zamknięciu.

## Funkcje

### `MaxWeightClosureProblem{T}()`

Tworzy nowy, pusty problem typu `T`.

Przykład:
```julia
prob = MaxWeightClosureProblem{Float64}()
```

### `set_weight!(problem::MaxWeightClosureProblem{T}, node::Int, weight::T)`

Ustawia wagę wierzchołka `node`. Funkcja automatycznie doda wierzchołek do grafu jeśli ten nie istnieje, zaktualizuje słownik wag i (jeżeli waga > 0) doda ją do `sum_of_all_positive_weights`.

Przykład:
```julia
set_weight!(prob, 1, 2.5)
set_weight!(prob, 2, -1.0)
```

### `get_weight(problem::MaxWeightClosureProblem{T}, node::Int)`

Zwraca wagę wierzchołka `node` (jeżeli brak, zwraca `zero(T)`).

### `get_max_closure(problem::MaxWeightClosureProblem{T})`

Zwraca wektor wierzchołków należących do ostatnio obliczonego maksymalnego zamknięcia.

### `get_max_closure_weight(problem::MaxWeightClosureProblem{T})`

Zwraca łączną wagę ostatnio obliczonego zamknięcia.

### `get_sum_of_all_positive_weights(problem::MaxWeightClosureProblem{T})`

Zwraca sumę wszystkich dodatnich wag ustawionych w problemie.

### `compute_max_weight_closure!(problem::MaxWeightClosureProblem{T})`

Rozwiązuje problem maksymalnego zamknięcia ważonego przy użyciu programowania liniowego (w kodzie użyty jest solver GLPK poprzez JuMP):

- Tworzy zmienne binarne `x[node]` (1 jeśli wierzchołek należy do zamknięcia).
- Maksymalizuje sumę wag wybranych wierzchołków: `sum(weights[node] * x[node])`.
- Dodaje ograniczenia zamknięcia: dla każdej krawędzi wychodzącej z u do v wymusza `x[u] <= x[v]` (jeśli u jest w zamknięciu, to v też musi być).
- Optymalizuje model, ustawia `problem.max_closure` i `problem.max_closure_weight` i zwraca wagę zamknięcia.

Jeśli graf jest pusty, funkcja ustawi puste zamknięcie i zwróci `zero(T)`.

**UWAGA**: na potrzeby projektu akceptuje się również puste zamknięcie, więc jeżeli waga maksymalnego zamknięcie jest mniejsza niż 0 funkcja zwróci 0 i puste zamknięcie

Przykład użycia:
```julia
prob = MaxWeightClosureProblem{Float64}()
set_weight!(prob, 1, 3.0)   # wierzchołek 1 z wagą +3
set_weight!(prob, 2, -2.0)  # wierzchołek 2 z wagą -2
set_weight!(prob, 3, 1.5)   # wierzchołek 3 z wagą +1.5

compute_max_weight_closure!(prob)
println("Max closure weight: ", get_max_closure_weight(prob))
println("Max closure nodes: ", get_max_closure(prob))
```

---

Plik źródłowy: `src/maximumWeightClosure.jl`.

