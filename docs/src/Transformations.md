# Transformacje problemów

Moduł `transformations.jl` zawiera funkcje umożliwiające przekształcanie wybranych typów problemów sieciowych na problem minimalnego kosztu przepływu ([`MinCostFlowProblem`](MinCostFlow.md)). Dzięki temu można wykorzystać algorytmy rozwiązujące ten typ problemu do rozwiązywania innych zagadnień sieciowych.

## Funkcje

### `maxFlow_to_minCostFlow`

```julia
maxFlow_to_minCostFlow(maxFlow_problem::MaxFlowProblem{T}) where {T<:Real}
```

Przekształca problem [`maksymalnego przepływu`](MaxFlow.md) w problem [`minimalnego kosztu przepływu`](MinCostFlow.md).  
Dodaje do grafu krawędź od ujścia do źródła o bardzo dużej przepustowości i ujemnym koszcie, co pozwala na wyznaczenie maksymalnego przepływu jako minimalnego kosztu.

**Argumenty:**
- `maxFlow_problem`: Obiekt typu [`MaxFlowProblem{T}`](MaxFlow.md).

**Zwraca:**  
Obiekt typu [`MinCostFlowProblem{T}`](MinCostFlow.md).

---

### `shortestPath_to_minCostFlow`

```julia
shortestPath_to_minCostFlow(sp_problem::ShortestPathProblem{T}) where {T<:Real}
```

Przekształca problem [`najkrótszej ścieżki`](ShortestPath.md) (`ShortestPathProblem`) w problem [`minimalnego kosztu przepływu`](MinCostFlow.md).  
Każda krawędź zachowuje swój koszt i przepustowość, a żądany przepływ jest ustawiony na 1.

**Argumenty:**
- `sp_problem`: Obiekt typu [`ShortestPathProblem{T}`](ShortestPath.md).

**Zwraca:**  
Obiekt typu [`MinCostFlowProblem{T}`](MinCostFlow.md).

---

### `assignment_to_minCostFlow`

```julia
assignment_to_minCostFlow(assignment_problem::AssignmentProblem{T}) where {T<:Real}
```

Przekształca problem [`dopasowania`](Assignment.md) (`AssignmentProblem`) w problem [`minimalnego kosztu przepływu`](MinCostFlow.md).  
Na podstawie macierzy kosztów tworzy graf. Liczba wierzchołków w grafie to suma liczby wierszy i liczby kolum macierzy. Krawędzie są dodawane na podstawie macierzy, każda krawędź ma koszt równy kosztowi z macierzy, przepustowność każdej krawędzi jest równa 1. Każdy wierzchołek nalężący wcześniej do zbioru pierwszego (numery wierszy) ma przypisany popyt przepływu 1, natomiast każdy wierzchołek nalężacy do zbioru drugiego (numery kolumn zwiększone o n (liczbę wierzchołków w każdym zbiorze) ma przypisany popyt przepływu -1.)

**Argumenty:**
- `assignment_problem`: Obiekt typu [`AssignmentProblem{T}`](Assignment.md).

**Zwraca:**  
Obiekt typu [`MinCostFlowProblem{T}`](MinCostFlow.md).

---

## Przykłady użycia

```julia
mf = MaxFlowProblem{Float64}(1, 3)
# ...dodawanie wierzchołków i krawędzi...
mcf = maxFlow_to_minCostFlow(mf)

sp = ShortestPathProblem{Float64}(1, 4)
# ...dodawanie krawędzi...
mcf2 = shortestPath_to_minCostFlow(sp)

asg = AssignmentProblem{Float64}(3)
# ...dodawanie krawędzi...
mcf3 = assignment_to_minCostFlow(asg)
```
