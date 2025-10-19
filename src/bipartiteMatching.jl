using Graphs
using GraphsMatching


"""
    BipartiteCardinalityMatchingProblem{T<:Real}

Struktura reprezentująca problem maksymalnego skojarzenia w grafie dwudzielnym (bipartite matching).

# Pola
- `graph::DiGraph` - graf skierowany dwudzielny

# Przykład
```julia
problem = BipartiteCardinalityMatchingProblem{Float64}(6)
add_edge_between_partitions!(problem, 1, 4)
add_edge_between_partitions!(problem, 2, 5)
weight, matching = compute_matching!(problem)
```
"""
mutable struct BipartiteCardinalityMatchingProblem{T<:Real}
    graph::DiGraph

    function BipartiteCardinalityMatchingProblem{T}(graph::DiGraph) where {T<:Real}
        new(graph)
    end
end


"""
    BipartiteCardinalityMatchingProblem{T}(n::Int) where {T<:Real}

Konstruktor tworzący pusty problem skojarzenia w grafie dwudzielnym z zadaną liczbą wierzchołków.

# Argumenty
- `n::Int` - liczba wierzchołków w grafie

# Zwraca
- `BipartiteCardinalityMatchingProblem{T}` - nowy problem z pustym grafem dwudzielnym
"""
function BipartiteCardinalityMatchingProblem{T}(n::Int) where {T<:Real}
    BipartiteCardinalityMatchingProblem{T}( DiGraph(n) )
end


"""
    add_edge_between_partitions!(problem::BipartiteCardinalityMatchingProblem{T}, from::Int, to::Int) where {T<:Real}

Dodaje krawędź między partycjami grafu dwudzielnego.

# Argumenty
- `problem::BipartiteCardinalityMatchingProblem{T}` - problem skojarzenia
- `from::Int` - indeks wierzchołka z pierwszej partycji
- `to::Int` - indeks wierzchołka z drugiej partycji

# Zwraca
- `BipartiteCardinalityMatchingProblem{T}` - zmodyfikowany problem

# Uwaga
- Funkcja sprawdza, czy dodanie krawędzi nie narusza dwudzielności grafu.
- Jeśli krawędź naruszy dwudzielność, zostanie usunięta i zgłoszony zostanie błąd `ArgumentError`.
"""
function add_edge_between_partitions!(problem::BipartiteCardinalityMatchingProblem{T}, from::Int, to::Int) where {T<:Real}
    add_edge!(problem.graph, from, to)
    if !is_bipartite(problem.graph)
        rem_edge!(problem.graph, from, to)
        throw(ArgumentError("Adding edge ($from, $to) violates bipartiteness of the graph"))
    end

    return problem
end


"""
    get_problem_graph(problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}

Zwraca graf problemu.
"""
function get_problem_graph(problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    compute_matching!(problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}

Oblicza maksymalne skojarzenie dla zadanego grafu dwudzielnego.

# Argumenty
- `problem::BipartiteCardinalityMatchingProblem{T}` - problem skojarzenia do rozwiązania

# Zwraca
- `(weight, matching)` - krotka zawierająca wagę skojarzenia oraz wektor skojarzeń dla lewej partycji

# Uwaga
- Do obliczeń używany jest algorytm węgierski z `GraphsMatching.jl`.
- Graf musi być dwudzielny, w przeciwnym razie zgłoszony zostanie błąd `ArgumentError`.
- Dla pustego grafu zwracana jest para `(0, Int[])`.
"""
function compute_matching!(problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}
    graph = get_problem_graph(problem)
    graph = SimpleGraph(graph) 

    if nv(graph) == 0
        return 0, Int[]
    end

    if !is_bipartite(graph)
        throw(ArgumentError("Graph is not bipartite"))
    end
    
    map = bipartite_map(graph)
    nr_l_partition = count(x -> x == 1, map)
    nr_r_partition = nv(graph) - nr_l_partition

    weights = zeros(nv(graph), nv(graph))
    for e in edges(graph)
        weights[src(e), dst(e)] = 1
    end

    matching = maximum_weight_maximal_matching(graph, weights, HungarianAlgorithm())
    
    srodek = Int(floor(length(matching.mate) / 2))
    return matching.weight, matching.mate[1:srodek]
end