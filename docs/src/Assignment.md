# AssignmentProblem

Moduł `assignment.jl` definiuje strukturę i funkcje do rozwiązywania problemu przydziału (assignment).

## Struktura

### `AssignmentProblem{T<:Real}`

Reprezentuje problem przydziału.

- `cost_matrix::Array{T, 2}` — macierz kosztów rozmiaru n×n; wiersze reprezentują obiekty po jednej stronie, kolumny po drugiej.
- `n::Int` — liczba wierzchołków (rozmiar obu partycji, macierz musi być kwadratowa).
- `total_cost::T` — łączny koszt przypisania po rozwiązaniu problemu.
- `assignments::Dict{Int, Int}` — słownik mapujący indeksy wierszy na przypisane indeksy kolumn (i -> j).

## Funkcje

### `AssignmentProblem{T}(cost_matrix::Array{T,2})`

Tworzy nowy problem przydziału z podaną macierzą kosztów. Macierz musi być kwadratowa; w przeciwnym razie funkcja zgłasza błąd.

**Przykład:**
```julia
costs = [10.0 2.0 8.0; 9.0 7.0 5.0; 3.0 6.0 4.0]
prob = AssignmentProblem{Float64}(costs)
```

### `AssignmentProblem{T}(n::Int)`

Inicjalizuje pusty problem rozmiaru `n` z macierzą kosztów wypełnioną `typemax(T)` (domyślnie bardzo dużymi kosztami) i zerowym `total_cost`.

**Przykład:**
```julia
prob = AssignmentProblem{Float64}(3)
set_cost!(prob, 1, 1, 10.0)
set_cost!(prob, 1, 2, 2.0)
# ... ustawić pozostałe koszty ...
```

### `get_total_cost(problem)`

Zwraca wartość `total_cost` obiektu `AssignmentProblem` (łączny koszt ostatnio obliczonego przypisania).

**Przykład:**
```julia
cost = get_total_cost(prob)
```

### `get_assignments(problem)`

Zwraca słownik `assignments` (mapowanie wiersz -> kolumna) utworzony przez `compute_assignment!`.

**Przykład:**
```julia
assigns = get_assignments(prob)
```

### `set_cost!(problem, n1::Int, n2::Int, cost::T)`

Ustawia pojedynczy koszt w macierzy kosztów `problem.cost_matrix[n1, n2] = cost`.

**Przykład:**
```julia
set_cost!(prob, 2, 3, 5.0)
```

### `compute_assignment!(problem)`

Rozwiązuje problem przy użyciu programowania liniowego. Oblicza `total_cost`, zapisuje powstałe pary do `assignments` i zapisuje je w strukturze `problem`.

**Przykład kompletnego użycia:**
```julia
# Konstrukcja z macierzą kosztów
costs = [10.0 2.0 8.0; 9.0 7.0 5.0; 3.0 6.0 4.0]
prob = AssignmentProblem{Float64}(costs)
compute_assignment!(prob)
println("Total cost: ", get_total_cost(prob))
println("Assignments: ", get_assignments(prob))

# Lub konstrukcja przez rozmiar i ustawianie kosztów pojedynczo
p2 = AssignmentProblem{Float64}(3)
set_cost!(p2, 1, 1, 10.0)
set_cost!(p2, 1, 2, 2.0)
set_cost!(p2, 1, 3, 8.0)
set_cost!(p2, 2, 1, 9.0)
set_cost!(p2, 2, 2, 7.0)
set_cost!(p2, 2, 3, 5.0)
set_cost!(p2, 3, 1, 3.0)
set_cost!(p2, 3, 2, 6.0)
set_cost!(p2, 3, 3, 4.0)
compute_assignment!(p2)
println("Total cost p2: ", get_total_cost(p2))
println("Assignments p2: ", get_assignments(p2))
```

---

Plik źródłowy: `src/assignment.jl`.