# NetworkFlowTransforms.jl

Biblioteka przekształceń i narzędzi pomocniczych dla problemów przepływu w sieciach. 
Biblioteka wykorzystuje:
- `Graphs.jl` do reprezentacji grafów
- `GraphsFlows.jl` do rozwiązywania problemów [`Problem Przepływu o Minimalnym Koszcie`](Struktury problemów i funkcje pomocnicze.md#Problem-Przepływu-o-Minimalnym-Koszcie) oraz [`Problem Maksymalnego Przepływu`](Struktury problemów i funkcje pomocnicze.md#Problem-Maksymalnego-Przepływu)
- `GraphsMatching.jl` do rozwiązania problemu [`Problem Maksymalnego Skojarzenia w Grafie Dwudzielnym`](Struktury problemów i funkcje pomocnicze.md#Problem-Maksymalnego-Skojarzenia-w-Grafie-Dwudzielnym)
- `Assignment.jl` do rozwiązywania problemu [`Problem Dopasowania o Minimalnym Koszcie`](Struktury problemów i funkcje pomocnicze.md#Problem-Dopasowania-o-Minimalnym-Koszcie)
- `JuMP` i `GLPK` do rozwiązywania problemu [`Problem Zamknięcia o Maksymalnej Wadze`](Struktury problemów i funkcje pomocnicze.md#Problem-Zamknięcia-o-Maksymalnej-Wadze)
- `Knapsacks.jl` do rozwiązywania problemu [`Problem Plecakowy`](Struktury problemów i funkcje pomocnicze.md#Problem-Plecakowy)


## Instalacja

W REPL Julii:

```julia
using Pkg
Pkg.add("NetworkFlowTransforms")
```

Następnie:

```julia
using NetworkFlowTransforms

```
