using Graphs
using GraphsFlows
using SparseArrays


"""
    MaxFlowProblem{T<:Real}

Struktura reprezentująca problem maksymalnego przepływu.

# Pola
- `graph::DiGraph` - graf skierowany
- `capacity_matrix::SparseMatrixCSC{T,Int}` - macierz przepustowości krawędzi
- `source::Int` - indeks węzła źródłowego
- `sink::Int` - indeks węzła ujściowego

# Przykład
```julia
problem = MaxFlowProblem{Float64}(4)
add_edge_mf!(problem, 1, 2, 10.0)
set_source!(problem, 1)
set_sink!(problem, 4)
max_flow, flow = compute_max_flow!(problem)
```
"""
mutable struct MaxFlowProblem{T<:Real}
    graph::DiGraph
    capacity_matrix::SparseMatrixCSC{T,Int}
    source::Int
    sink::Int

    function MaxFlowProblem{T}(graph::DiGraph, capacity_matrix::SparseMatrixCSC{T,Int}) where {T<:Real}
        n = nv(graph)
        if size(capacity_matrix, 1) != n || size(capacity_matrix, 2) != n
            throw(ArgumentError("capacity_matrix must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, capacity_matrix, 0, 0)
    end

    function MaxFlowProblem{T}(graph::DiGraph, capacity_matrix::AbstractMatrix{T}) where {T<:Real}
        n = nv(graph)
        if size(capacity_matrix, 1) != n || size(capacity_matrix, 2) != n
            throw(ArgumentError("capacity_matrix must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, sparse(capacity_matrix), 0, 0)
    end
end


"""
    MaxFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}

Konstruktor tworzący pusty problem maksymalnego przepływu z zadaną liczbą wierzchołków.

# Argumenty
- `nr_of_vertices::Int` - liczba wierzchołków w grafie

# Zwraca
- `MaxFlowProblem{T}` - nowy problem z pustym grafem i wyzerowaną macierzą przepustowości
"""
function MaxFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}
    MaxFlowProblem{T}(DiGraph(nr_of_vertices), spzeros(T, nr_of_vertices, nr_of_vertices))
end


"""
    add_edge_mf!(problem::MaxFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Dodaje krawędź do problemu maksymalnego przepływu wraz z jej przepustowością.

# Argumenty
- `problem::MaxFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego
- `to::Int` - indeks węzła docelowego
- `capacity::T` - przepustowość krawędzi
"""
function add_edge_mf!(problem::MaxFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    add_edge!(problem.graph, from, to)
    problem.capacity_matrix[from, to] = capacity
    return nothing
end


"""
    get_problem_graph(problem::MaxFlowProblem{T}) where {T<:Real}

Zwraca graf problemu.
"""
function get_problem_graph(problem::MaxFlowProblem{T}) where {T<:Real}
    return problem.graph
end

"""
    get_capacity_matrix(problem::MaxFlowProblem{T}) where {T<:Real}

Zwraca macierz przepustowości krawędzi.
"""
function get_capacity_matrix(problem::MaxFlowProblem{T}) where {T<:Real}
    return problem.capacity_matrix
end


"""
    set_edge_capacity!(problem::MaxFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Ustawia przepustowość dla pojedynczej krawędzi.
"""
function set_edge_capacity!(problem::MaxFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    if !has_edge(problem.graph, from, to)
        throw(ArgumentError("Edge does not exist in the graph: from=$from, to=$to"))
    end
    problem.capacity_matrix[from, to] = capacity
    return nothing
end


"""
    set_edges_capacities!(problem::MaxFlowProblem{T}, capacity_matrix::AbstractMatrix{T}) where {T<:Real}

Ustawia przepustowości wszystkich krawędzi za pomocą macierzy.
"""
function set_edges_capacities!(problem::MaxFlowProblem{T}, capacity_matrix::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(capacity_matrix, 1) != n || size(capacity_matrix, 2) != n
        throw(ArgumentError("capacity_matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.capacity_matrix = sparse(capacity_matrix)
    return nothing
end


""" 
    get_source(problem::MaxFlowProblem)

Zwraca indeks węzła źródłowego. 
"""
get_source(problem::MaxFlowProblem) = problem.source

""" 
    get_sink(problem::MaxFlowProblem)

Zwraca indeks węzła ujściowego. 
"""
get_sink(problem::MaxFlowProblem) = problem.sink


""" 
    set_source!(problem::MaxFlowProblem, source::Int)

Ustawia węzeł źródłowy problemu. 
"""
set_source!(problem::MaxFlowProblem, source::Int) = (problem.source = source)


""" 
    set_sink!(problem::MaxFlowProblem, sink::Int)

Ustawia węzeł ujściowy problemu. 
"""
set_sink!(problem::MaxFlowProblem, sink::Int) = (problem.sink = sink)


"""
    compute_max_flow!(problem::MaxFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Oblicza maksymalny przepływ dla zadanego problemu.

# Argumenty
- `problem::MaxFlowProblem{T}` - problem przepływu do rozwiązania
- `source::Union{Int, Nothing}` - opcjonalny węzeł źródłowy (nadpisuje wartość w problemie)
- `sink::Union{Int, Nothing}` - opcjonalny węzeł ujściowy (nadpisuje wartość w problemie)

# Zwraca
- `(max_flow, flow_matrix)` - krotka zawierająca wartość maksymalnego przepływu oraz macierz przepływów na krawędziach

# Uwaga
- Do obliczeń używana jest implementacja Edmonds-Karpa z `GraphsFlows.jl`.
"""
function compute_max_flow!(problem::MaxFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}
    if source != nothing
        set_source!(problem, source)
    else
        source = get_source(problem)
    end
    if sink != nothing
        set_sink!(problem, sink)
    else
        sink = get_sink(problem)
    end
    max_flow, flow_matrix = maximum_flow(get_problem_graph(problem), source, sink, get_capacity_matrix(problem), algorithm=EdmondsKarpAlgorithm())
    return max_flow, flow_matrix 
end