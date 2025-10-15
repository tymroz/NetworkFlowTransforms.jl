# Transformacje problemów

Moduł `transformations.jl` zawiera funkcje umożliwiające przekształcanie wybranych typów problemów sieciowych na problem minimalnego kosztu przepływu ([`MinCostFlowProblem`](MinCostFlow.md)) lub problem maksymalnego przepływu ([`MaxFlowProblem`](MaxFlow.md)). Dzięki temu można wykorzystać algorytmy rozwiązujące te typy problemów do rozwiązywania innych zagadnień sieciowych.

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
- Obiekt typu [`MinCostFlowProblem{T}`](MinCostFlow.md).

**Przykład**:
```julia
mf = MaxFlowProblem{Float64}(1, 3)
# ...dodawanie wierzchołków i krawędzi...
mcf = maxFlow_to_minCostFlow(mf)
```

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
- Obiekt typu [`MinCostFlowProblem{T}`](MinCostFlow.md).

**Przykład**:
```julia
sp = ShortestPathProblem{Float64}(1, 4)
# ...dodawanie krawędzi...
mcf = shortestPath_to_minCostFlow(sp)
```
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
- Obiekt typu [`MinCostFlowProblem{T}`](MinCostFlow.md).

**Przykład**:
```julia
asg = AssignmentProblem{Float64}(3)
# ...dodawanie krawędzi...
mcf = assignment_to_minCostFlow(asg)
```

---

### `bipartieMatching_to_maxFlow`

```julia
bipartieMatching_to_maxFlow(bp_problem::BipartieMatchingProblem{T}) where {T<:Real}
```

Przekształca problem [`maksymalnego dopasowania w grafie dwudzielnym`](BipartieMatching.md) w problem [`maksymalnego przepływu`](MaxFlow.md).
Przekształcenie problemu dopasowania w grafie dwudzielnym (bipartite matching) w problem maksymalnego przepływu (max flow) polega na zbudowaniu sieci przepływowej:
- Dodajemy źródło (przyjmujące następny wolny numer id w grafie) i ujście (przyjmujące id o jeden większy niż źródło).
- Wszystkie wierzchołki z jednej części grafu dwudzielnego łączymy krawędziami o przepustowości 1 ze źródłem.
- Wszystkie wierzchołki z drugiej części łączymy krawędziami o przepustowości 1 z ujściem.
- Oryginalne krawędzie grafu dwudzielnego łączą odpowiednie wierzchołki obu części i mają przepustowość 1.
Maksymalny przepływ w tak skonstruowanej sieci odpowiada maksymalnemu dopasowaniu w grafie dwudzielnym.


**Argumenty:**
- `mwc_problem`: Obiekt typu [`BipartieMatchingProblem{T}`](BipartieMatching.md).

**Zwraca:**
- Obiekt typu [`MaxFlowProblem{T}`](MaxFlow.md).

**Przykład:**
```julia
bp = BipartieMatchingProblem{Float64}(3, 3)
# ...dodawanie krawędzi...
mf = bipartieMatching_to_maxFlow(bp)
```

---

### `maximumWeightClosure_to_maxFlow`

```julia
maximumWeightClosure_to_maxFlow(mwc_problem::MaxWeightClosureProblem{T}) where {T<:Real}
```

Przekształca [`problem maksymalnego zamknięcia ważonego`](MaximumWeightClosure.md)) w problem [`maksymalnego przepływu`](MaxFlow.md).

Opis transformacji:
- Dodajemy dwa mowe wierzcholki grafu źródło i ujście.
- Dla każdego wierzchołka o dodatniej wadze dodawana jest krawędź ze źródła do tego wierzchołka o przepustowości równej wartości wagi.
- Dla każdego wierzchołka o ujemnej wadze dodawana jest krawędź z tego wierzchołka do ujścia o przepustowości równej bezwzględnej wartości wagi.
- Dla każdej oryginalnej krawędzi grafu dodawana jest krawędź o bardzo dużej (praktycznie nieskończonej) przepustowości, aby wymusić własność zamknięcia (jeżeli wierzchołek u jest wybrany to jego następnik v także musi być wybrany).


**Argumenty:**
- `mwc_problem`: Obiekt typu [`MaxWeightClosureProblem{T}`](MaximumWeightClosure.md).

**Zwraca:**
- Obiekt typu [`MaxFlowProblem{T}`](MaxFlow.md).

**Przykład:**
```julia
mwc = MaxWeightClosureProblem{Float64}()
set_weight!(mwc, 1, 3.0)
set_weight!(mwc, 2, -2.0)
set_weight!(mwc, 3, 1.5)

mf = maximumWeightClosure_to_maxFlow(mwc)
```

---

Plik źródłowy: `src/transformations.jl`.