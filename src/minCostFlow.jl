using GLPK
using Graphs
using GraphsFlows
using SparseArrays


"""
    MinCostFlowProblem{T<:Real}

Struktura reprezentująca problem minimum cost flow.

# Pola
- `graph::DiGraph` - graf skierowany reprezentujący sieć
- `node_demand::AbstractVector{T}` - wektor zapotrzebowań węzłów (dodatnie = źródła, ujemne = ujścia)
- `edge_capacity::SparseMatrixCSC{T,Int}` - macierz przepustowości krawędzi
- `edge_cost::SparseMatrixCSC{T,Int}` - macierz kosztów jednostkowych krawędzi
- `source::Int` - węzeł źródłowy
- `sink::Int` - węzeł ujściowy

# Przykład
```julia
problem = MinCostFlowProblem{Float64}(5)
add_edge_mcf!(problem, 1, 2, 10.0, 2.0)
set_node_demand!(problem, 1, 5.0)
```
"""
mutable struct MinCostFlowProblem{T<:Real}
    graph::DiGraph
    node_demand::AbstractVector{T}
	edge_capacity::SparseMatrixCSC{T,Int}
	edge_cost::SparseMatrixCSC{T,Int}
    source::Int
    sink::Int
    
    function MinCostFlowProblem{T}(graph::DiGraph, node_demand::AbstractVector{T}, edge_capacity::SparseMatrixCSC{T,Int}, edge_cost::SparseMatrixCSC{T,Int}) where {T<:Real}
        n = nv(graph)
        if length(node_demand) != n
            throw(ArgumentError("node_demand length must match number of vertices: length=$(length(node_demand)), graph has $n vertices"))
        end
        if size(edge_capacity, 1) != n || size(edge_capacity, 2) != n
            throw(ArgumentError("edge_capacity must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_cost, 1) != n || size(edge_cost, 2) != n
            throw(ArgumentError("edge_cost must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, node_demand, edge_capacity, edge_cost)
    end

    function MinCostFlowProblem{T}(graph::DiGraph, node_demand::AbstractVector{T}, edge_capacity::AbstractMatrix{T}, edge_cost::AbstractMatrix{T}) where {T<:Real}
        n = nv(graph)
        if length(node_demand) != n
            throw(ArgumentError("node_demand length must match number of vertices: length=$(length(node_demand)), graph has $n vertices"))
        end
        if size(edge_capacity, 1) != n || size(edge_capacity, 2) != n
            throw(ArgumentError("edge_capacity must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_cost, 1) != n || size(edge_cost, 2) != n
            throw(ArgumentError("edge_cost must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, node_demand, sparse(edge_capacity), sparse(edge_cost))
    end
end


"""
    MinCostFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}

Konstruktor tworzący pusty problem minimum cost flow z zadaną liczbą wierzchołków.

# Argumenty
- `nr_of_vertices::Int` - liczba wierzchołków w grafie

# Zwraca
- `MinCostFlowProblem{T}` - nowy problem z pustym grafem i wyzerowanymi parametrami

# Przykład
```julia
problem = MinCostFlowProblem{Float64}(10)
```
"""
function MinCostFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}
    MinCostFlowProblem{T}(
        DiGraph(nr_of_vertices),
        zeros(T, nr_of_vertices),
        spzeros(T, nr_of_vertices, nr_of_vertices),
        spzeros(T, nr_of_vertices, nr_of_vertices)
    )
end


"""
    get_problem_graph(problem::MinCostFlowProblem{T}) where {T<:Real}

Zwraca graf problemu.
"""
function get_problem_graph(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_node_demand(problem::MinCostFlowProblem{T}, node::Int) where {T<:Real}

Zwraca zapotrzebowanie dla danego węzła.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `node::Int` - indeks węzła

# Zwraca
- `T` - zapotrzebowanie węzła (dodatnie dla źródeł, ujemne dla ujść)
"""
function get_node_demand(problem::MinCostFlowProblem{T}, node::Int) where {T<:Real}
    return problem.node_demand[node]
end


"""
    get_nodes_demand_vector(problem::MinCostFlowProblem{T}) where {T<:Real}

Zwraca wektor zapotrzebowań wszystkich węzłów.
"""
function get_nodes_demand_vector(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.node_demand
end


"""
    get_edge_capacity_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}

Zwraca macierz przepustowości krawędzi.
"""
function get_edge_capacity_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.edge_capacity
end


"""
    get_edge_cost_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}

Zwraca macierz kosztów jednostkowych krawędzi.
"""
function get_edge_cost_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.edge_cost
end


"""
    set_node_demand!(problem::MinCostFlowProblem{T}, node::Int, demand::T) where {T<:Real}

Ustawia zapotrzebowanie dla pojedynczego węzła.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `node::Int` - indeks węzła
- `demand::T` - zapotrzebowanie (dodatnie dla źródeł, ujemne dla ujść)

# Przykład
```julia
set_node_demand!(problem, 1, 10.0)  # węzeł 1 jest źródłem o mocy 10
set_node_demand!(problem, 5, -10.0) # węzeł 5 jest ujściem o mocy 10
```
"""
function set_node_demand!(problem::MinCostFlowProblem{T}, node::Int, demand::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= node <= n)
        throw(ArgumentError("Node index out of range: node=$node, graph has $n vertices"))
    end
    problem.node_demand[node] = demand
    return nothing
end


"""
    set_nodes_demands!(problem::MinCostFlowProblem{T}, demands::AbstractVector{T}) where {T<:Real}

Ustawia zapotrzebowania dla wszystkich węzłów jednocześnie.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `demands::AbstractVector{T}` - wektor zapotrzebowań o długości równej liczbie wierzchołków
"""
function set_nodes_demands!(problem::MinCostFlowProblem{T}, demands::AbstractVector{T}) where {T<:Real}
    n = nv(problem.graph)
    if length(demands) != n
        throw(ArgumentError("Demands vector length must match number of vertices: length=$(length(demands)), graph has $n vertices"))
    end
    problem.node_demand .= demands
    return nothing
end


"""
    set_edge_capacity!(problem::MinCostFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Ustawia przepustowość dla pojedynczej krawędzi.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `capacity::T` - przepustowość krawędzi
"""
function set_edge_capacity!(problem::MinCostFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_capacity[from, to] = capacity
    return nothing
end


"""
    set_edges_capacities!(problem::MinCostFlowProblem{T}, capacities::AbstractMatrix{T}) where {T<:Real}

Ustawia przepustowości wszystkich krawędzi za pomocą macierzy.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `capacities::AbstractMatrix{T}` - macierz n×n przepustowości
"""
function set_edges_capacities!(problem::MinCostFlowProblem{T}, capacities::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(capacities, 1) != n || size(capacities, 2) != n
        throw(ArgumentError("Capacities matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.edge_capacity .= capacities
    return nothing
end


"""
    set_edge_cost!(problem::MinCostFlowProblem{T}, from::Int, to::Int, cost::T) where {T<:Real}

Ustawia koszt jednostkowy dla pojedynczej krawędzi.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `cost::T` - koszt jednostkowy przepływu przez krawędź
"""
function set_edge_cost!(problem::MinCostFlowProblem{T}, from::Int, to::Int, cost::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_cost[from, to] = cost
    return nothing
end


"""
    set_edges_costs!(problem::MinCostFlowProblem{T}, costs::AbstractMatrix{T}) where {T<:Real}

Ustawia koszty jednostkowe wszystkich krawędzi za pomocą macierzy.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `costs::AbstractMatrix{T}` - macierz n×n kosztów jednostkowych
"""
function set_edges_costs!(problem::MinCostFlowProblem{T}, costs::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(costs, 1) != n || size(costs, 2) != n
        throw(ArgumentError("Costs matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.edge_cost .= costs
    return nothing
end


"""
    add_edge_mcf!(problem::MinCostFlowProblem{T}, from::Int, to::Int, capacity::T, cost::T) where {T<:Real}

Dodaje krawędź do problemu przepływu wraz z jej przepustowością i kosztem.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego
- `to::Int` - indeks węzła docelowego
- `capacity::T` - przepustowość krawędzi
- `cost::T` - koszt jednostkowy przepływu

# Przykład
```julia
add_edge_mcf!(problem, 1, 2, 15.0, 3.0)
```
"""
function add_edge_mcf!(problem::MinCostFlowProblem{T}, from::Int, to::Int, capacity::T, cost::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    add_edge!(problem.graph, from, to)
    problem.edge_capacity[from, to] = capacity
    problem.edge_cost[from, to] = cost
    return nothing
end


"""
    get_source(problem::MinCostFlowProblem)

Zwraca indeks węzła źródłowego.
"""
get_source(problem::MinCostFlowProblem) = problem.source


"""
    get_sink(problem::MinCostFlowProblem)

Zwraca indeks węzła ujściowego.
"""
get_sink(problem::MinCostFlowProblem) = problem.sink


"""
    set_source!(problem::MinCostFlowProblem, source::Int)

Ustawia węzeł źródłowy problemu.
"""
set_source!(problem::MinCostFlowProblem, source::Int) = (problem.source = source)


"""
    set_sink!(problem::MinCostFlowProblem, sink::Int)

Ustawia węzeł ujściowy problemu.
"""
set_sink!(problem::MinCostFlowProblem, sink::Int) = (problem.sink = sink)


"""
    compute_min_cost_flow!(problem::MinCostFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Oblicza minimum cost flow dla zadanego problemu używając solvera GLPK.

# Argumenty
- `problem::MinCostFlowProblem{T}` - problem przepływu do rozwiązania
- `source::Union{Int, Nothing}` - opcjonalny węzeł źródłowy (nadpisuje wartość w problemie)
- `sink::Union{Int, Nothing}` - opcjonalny węzeł ujściowy (nadpisuje wartość w problemie)

# Zwraca
- `(flow_cost, flow)` - krotka zawierająca:
  - `flow_cost` - całkowity koszt optymalnego przepływu
  - `flow` - macierz przepływów na krawędziach

# Przykład
```julia
cost, flow_matrix = compute_min_cost_flow!(problem, 1, 5)
println("Optymalny koszt: ", cost)
```
"""
function compute_min_cost_flow!(problem::MinCostFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}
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
    flow = mincost_flow(
        get_problem_graph(problem), 
        get_nodes_demand_vector(problem), 
        get_edge_capacity_matrix(problem), 
        get_edge_cost_matrix(problem), 
        GLPK.Optimizer,
        edge_demand=nothing,
        source_nodes=[get_source(problem)], 
        sink_nodes=[get_sink(problem)]
        )
    
    flow_cost = sum(flow[i,j] * problem.edge_cost[i,j] for i in 1:nv(problem.graph) for j in 1:nv(problem.graph) )
    
    return flow_cost, flow
end