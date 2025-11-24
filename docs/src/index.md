# NetworkFlowTransforms.jl

Kompleksowa biblioteka Julii do rozwiązywania klasycznych problemów optymalizacji dyskretnej z wykorzystaniem przekształceń przepływu w sieciach. Biblioteka oferuje ujednolicony interfejs do modelowania i rozwiązywania różnorodnych problemów optymalizacyjnych poprzez ich transformację do problemów przepływu.

## Główne funkcjonalności

Biblioteka implementuje struktury i algorytmy dla następujących problemów:

- **Przepływ o minimalnym koszcie** — klasyczny problem MCF z liniowymi kosztami
- **Przepływ o wypukłym koszcie** — MCF z wypukłymi funkcjami kosztów (capacity-scaling)
- **Przepływ o minimalnym koszcie z niezerowymi dolnymi ograniczeniami** — MCF z dolnymi ograniczeniami przepływu
- **Maksymalny przepływ** — algorytm Edmondsa-Karpa
- **Najkrótsza ścieżka** — algorytmy dla grafów skierowanych
- **Problem przydziału** — optymalne przydzielanie zasobów
- **Maksymalne skojarzenie w grafie dwudzielnym** — problem matching
- **Domknięcie o maksymalnej wadze** — redukcja do problemu maksymalnego przepływu
- **Problem plecakowy** — programowanie dynamiczne
- **Problem dynamic lot-sizing** — optymalizacja produkcji i magazynowania

Wszystkie problemy można modelować za pomocą intuicyjnych funkcji API i rozwiązywać za jednym poleceniem.

## Zależności

Biblioteka wykorzystuje następujące pakiety:

| Pakiet | Zastosowanie |
|--------|-------------|
| `Graphs.jl` | Reprezentacja grafów skierowanych i operacje na nich |
| `GraphsFlows.jl` | Algorytmy dla przepływu maksymalnego i minimalnego kosztu |
| `GraphsMatching.jl` | Skojarzenia w grafach dwudzielnych |
| `Assignment.jl` | Problem przydziału (Hungarian algorithm) |
| `Knapsacks.jl` | Problem plecakowy (programowanie dynamiczne) |
| `JuMP` | Modelowanie problemów programowania liniowego |
| `GLPK` | Solver dla LP (problemy z dolnymi ograniczeniami, itp.) |
| `DataStructures.jl` | Priority queues i inne struktury danych |

## Instalacja

### Instalacja ze źródła (development)

Jeśli masz lokalną kopię repozytorium:

```julia
using Pkg
Pkg.develop(path="/ścieżka/do/NetworkFlowTransforms.jl")
```

Lub w trybie pakietu (z folderu projektu):

```bash
cd NetworkFlowTransforms.jl
```

Następnie w REPL Julii:

```julia
using Pkg
Pkg.activate(".")
Pkg.instantiate()
```

### Import biblioteki

Po zainstalowaniu możesz importować bibliotekę:

```julia
using NetworkFlowTransforms
```

### Weryfikacja instalacji

Aby sprawdzić, czy biblioteka zainstalowała się poprawnie:

```julia
using NetworkFlowTransforms

# Utwórz prosty problem
problem = MinCostFlowProblem{Float64}(4)
add_edge_mcf!(problem, 1, 2, 10.0, 2.0)

println("Biblioteka zainstalowana prawidłowo!")
```

## Struktura dokumentacji

- **[Struktury problemów i funkcje pomocnicze](Struktury problemów i funkcje pomocnicze.md)** — detailowy opis każdego problemu, struktury danych i dostępnych funkcji
- **[Transformacje](Transformacje.md)** — przekształcenia problemów optymalizacyjnych do problemów przepływu w sieciach
