using Graphs
using SparseArrays


"""
    ShortestPathProblem{T<:Real}

Struktura reprezentująca problem najkrótszej ścieżki w grafie skierowanym.

# Pola
- `graph::DiGraph` - graf skierowany reprezentujący sieć
- `weights::SparseMatrixCSC{T,Int}` - macierz wag krawędzi (n×n)
- `source::Int` - wierzchołek źródłowy
- `target::Int` - wierzchołek docelowy

Przykład
```julia
problem = ShortestPathProblem{Float64}(5)
add_edge_sp!(problem, 1, 2, 3.5)
set_source!(problem, 1)
set_target!(problem, 5)
dist = compute_shortest_path!(problem)
```
"""
mutable struct ShortestPathProblem{T<:Real}
    graph::DiGraph
    weights::SparseMatrixCSC{T,Int}
    source::Int
    target::Int

    function ShortestPathProblem{T}(graph::DiGraph, weights::SparseMatrixCSC{T,Int}, source::Int, target::Int) where {T<:Real}
        n = nv(graph)
        if size(weights, 1) != n || size(weights, 2) != n
            throw(ArgumentError("weights matrix must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, weights, source, target)
    end

    function ShortestPathProblem{T}(graph::DiGraph, weights::AbstractMatrix{T}, source::Int, target::Int) where {T<:Real}
        n = nv(graph)
        if size(weights, 1) != n || size(weights, 2) != n
            throw(ArgumentError("weights matrix must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, sparse(weights), source, target)
    end
end


"""
    ShortestPathProblem{T}(nr_of_vertices::Int) where {T<:Real}

Konstruktor tworzący pusty problem najkrótszej ścieżki z zadaną liczbą wierzchołków.

# Argumenty
- `nr_of_vertices::Int` - liczba wierzchołków w grafie

# Zwraca
- `ShortestPathProblem{T}` - nowy problem z pustym grafem i wyzerowanymi parametrami

# Przykład
```julia
problem = ShortestPathProblem{Float64}(10)
```
"""
function ShortestPathProblem{T}(nr_of_vertices::Int) where {T<:Real}
    graph = DiGraph(nr_of_vertices)
    weights = spzeros(T, nr_of_vertices, nr_of_vertices)
    source = 1
    target = nr_of_vertices
    ShortestPathProblem{T}(graph, weights, source, target)
end


"""Zwraca graf powiązany z `problem`."""
function get_problem_graph(problem::ShortestPathProblem{T}) where {T<:Real}
    return problem.graph
end


"""Zwraca macierz wag krawędzi powiązaną z `problem`."""
function get_weights_matrix(problem::ShortestPathProblem{T}) where {T<:Real}
    return problem.weights
end


"""
    get_edge_weight(problem, from, to)

Zwraca wagę krawędzi (from -> to). Rzuca `ArgumentError` jeśli indeksy są poza zakresem.
"""
function get_edge_weight(problem::ShortestPathProblem{T}, from::Int, to::Int) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    return problem.weights[from, to]
end


"""
    set_edge_weight!(problem, from, to, weight)

Ustawia wagę istniejącej krawędzi. Rzuca `ArgumentError` jeśli krawędź nie istnieje lub indeksy są poza zakresem.
"""
function set_edge_weight!(problem::ShortestPathProblem{T}, from::Int, to::Int, weight::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    if !has_edge(problem.graph, from, to)
        throw(ArgumentError("Edge does not exist in the graph: from=$from, to=$to"))
    end
    problem.weights[from, to] = weight
    return nothing
end


"""
    set_edges_weights!(problem, weights_matrix)

Ustawia macierz wag dla wszystkich krawędzi. Macierz musi być n×n.
"""
function set_edges_weights!(problem::ShortestPathProblem{T}, weights_matrix::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(weights_matrix, 1) != n || size(weights_matrix, 2) != n
        throw(ArgumentError("weights_matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.weights = sparse(weights_matrix)
    return nothing
end


"""
    add_edge_sp!(problem, from, to, weight)

Dodaje krawędź skierowaną do grafu oraz ustawia jej wagę.
"""
function add_edge_sp!(problem::ShortestPathProblem{T}, from::Int, to::Int, weight::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    add_edge!(problem.graph, from, to)
    problem.weights[from, to] = weight
    return nothing
end


"""
    get_source(problem::ShortestPathProblem{T}) where {T<:Real}

Zwraca indeks węzła źródłowego.
"""
get_source(problem::ShortestPathProblem{T}) where {T<:Real} = problem.source


"""
    get_target(problem::ShortestPathProblem{T}) where {T<:Real}

Zwraca indeks wierzchołka docelowego.
"""
get_target(problem::ShortestPathProblem{T}) where {T<:Real} = problem.target


"""
    set_source!(problem::ShortestPathProblem{T}, source::Int) where {T<:Real}

Ustawia wierzchołek źródłowy problemu.
"""
set_source!(problem::ShortestPathProblem{T}, source::Int) where {T<:Real} = (problem.source = source)


"""
    set_target!(problem::ShortestPathProblem{T}, target::Int) where {T<:Real}

Ustawia wierzchołek docelowy problemu.
"""
set_target!(problem::ShortestPathProblem{T}, target::Int) where {T<:Real} = (problem.target = target)


"""
    compute_shortest_path!(problem::ShortestPathProblem{T}, has_negative_edges::Bool, source::Union{Int, Nothing} = nothing, target::Union{Int, Nothing} = nothing) where {T<:Real}

Oblicza najkrótszą odległość z `source` do `target` używając Dijkstry jeśli graf ma tylko nieujemne wagi krawędzi lub Bellman-Ford jeśli w grafie są ujemne wagi krawędzi.

Argumenty:
- `problem::ShortestPathProblem{T}` - problem zdefiniowany przez graf i macierz wag
- `has_negative_edges` - zmienna boolowska określająca czy w grafie są ujemne wagi krawędzi (true -> ma ujemne wagi, false -> ma nieujemne wagi)
- `source::Union{Int, Nothing}` - (opcjonalne) nadpisanie wierzchołka źródłowego
- `target::Union{Int, Nothing}` - (opcjonalne) nadpisanie wierzchołka docelowego

Zwraca:
- odległość typu `T` z `source` do `target` (może być `Inf` jeśli brak ścieżki)
"""
function compute_shortest_path!(problem::ShortestPathProblem{T}, has_negative_edges::Bool, source::Union{Int, Nothing} = nothing, target::Union{Int, Nothing} = nothing) where {T<:Real}
    source = isnothing(source) ? get_source(problem) : source
    target = isnothing(target) ? get_target(problem) : target
    
    set_source!(problem, source)
    set_target!(problem, target)
    
    weights = get_weights_matrix(problem)
    graph = get_problem_graph(problem)
    
    result = if has_negative_edges
        bellman_ford_shortest_paths(graph, source, weights)
    else
        dijkstra_shortest_paths(graph, source, weights)
    end
    
    return result.dists[target]
end
