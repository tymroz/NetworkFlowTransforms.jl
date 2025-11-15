using JuMP
using GLPK
using Graphs
using GraphsFlows
using SparseArrays


"""
    NonzeroLowerBoundsMCFProblem{T<:Real}

Struktura reprezentująca problem minimum cost flow z niezerowymi dolnymi ograniczeniami przepływu.

W standardowym problemie MCF mamy ograniczenia 0 ≤ f(i,j) ≤ u(i,j). W tym problemie
każda krawędź (i,j) ma dodatkowo dolne ograniczenie l(i,j), tak że l(i,j) ≤ f(i,j) ≤ u(i,j).

# Pola
- `graph::DiGraph` - graf skierowany reprezentujący sieć
- `node_demand::AbstractVector{T}` - wektor zapotrzebowań węzłów (ujemne = źródła, dodatnie = ujścia)
- `edge_lower_bound::SparseMatrixCSC{T,Int}` - macierz dolnych ograniczeń przepływu l(i,j)
- `edge_capacity::SparseMatrixCSC{T,Int}` - macierz górnych ograniczeń przepływu (przepustowości) u(i,j)
- `edge_cost::SparseMatrixCSC{T,Int}` - macierz kosztów jednostkowych c(i,j)
- `source::Int` - węzeł źródłowy
- `sink::Int` - węzeł ujściowy

# Przykład
```julia
problem = NonzeroLowerBoundsMCFProblem{Float64}(5)
add_edge_nzlb!(problem, 1, 2, 5.0, 15.0, 3.0)  # dolne=5, górne=15, koszt=3
set_node_demand!(problem, 1, -20.0)  # węzeł 1 jest źródłem
set_node_demand!(problem, 5, 20.0)   # węzeł 5 jest ujściem
```
"""
mutable struct NonzeroLowerBoundsMCFProblem{T<:Real}
    graph::DiGraph
    node_demand::AbstractVector{T}
    edge_lower_bound::SparseMatrixCSC{T,Int}
    edge_capacity::SparseMatrixCSC{T,Int}
    edge_cost::SparseMatrixCSC{T,Int}
    source::Int
    sink::Int
    
    function NonzeroLowerBoundsMCFProblem{T}(graph::DiGraph, node_demand::AbstractVector{T}, edge_lower_bound::SparseMatrixCSC{T,Int}, edge_capacity::SparseMatrixCSC{T,Int}, edge_cost::SparseMatrixCSC{T,Int}) where {T<:Real}
        n = nv(graph)
        if length(node_demand) != n
            throw(ArgumentError("node_demand length must match number of vertices: length=$(length(node_demand)), graph has $n vertices"))
        end
        if size(edge_lower_bound, 1) != n || size(edge_lower_bound, 2) != n
            throw(ArgumentError("edge_lower_bound must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_capacity, 1) != n || size(edge_capacity, 2) != n
            throw(ArgumentError("edge_capacity must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_cost, 1) != n || size(edge_cost, 2) != n
            throw(ArgumentError("edge_cost must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, node_demand, edge_lower_bound, edge_capacity, edge_cost)
    end

    function NonzeroLowerBoundsMCFProblem{T}(graph::DiGraph, node_demand::AbstractVector{T}, edge_lower_bound::AbstractMatrix{T}, edge_capacity::AbstractMatrix{T}, edge_cost::AbstractMatrix{T}) where {T<:Real}
        n = nv(graph)
        if length(node_demand) != n
            throw(ArgumentError("node_demand length must match number of vertices: length=$(length(node_demand)), graph has $n vertices"))
        end
        if size(edge_lower_bound, 1) != n || size(edge_lower_bound, 2) != n
            throw(ArgumentError("edge_lower_bound must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_capacity, 1) != n || size(edge_capacity, 2) != n
            throw(ArgumentError("edge_capacity must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_cost, 1) != n || size(edge_cost, 2) != n
            throw(ArgumentError("edge_cost must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, node_demand, sparse(edge_lower_bound), sparse(edge_capacity), sparse(edge_cost))
    end
end


"""
    NonzeroLowerBoundsMCFProblem{T}(nr_of_vertices::Int) where {T<:Real}

Konstruktor tworzący pusty problem MCF z niezerowymi dolnymi ograniczeniami z zadaną liczbą wierzchołków.

# Argumenty
- `nr_of_vertices::Int` - liczba wierzchołków w grafie

# Zwraca
- `NonzeroLowerBoundsMCFProblem{T}` - nowy problem z pustym grafem i wyzerowanymi parametrami

# Przykład
```julia
problem = NonzeroLowerBoundsMCFProblem{Float64}(10)
```
"""
function NonzeroLowerBoundsMCFProblem{T}(nr_of_vertices::Int) where {T<:Real}
    NonzeroLowerBoundsMCFProblem{T}(
        DiGraph(nr_of_vertices),
        zeros(T, nr_of_vertices),
        spzeros(T, nr_of_vertices, nr_of_vertices),
        spzeros(T, nr_of_vertices, nr_of_vertices),
        spzeros(T, nr_of_vertices, nr_of_vertices)
    )
end


"""
    get_problem_graph(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Zwraca graf problemu.
"""
function get_problem_graph(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_node_demand(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int) where {T<:Real}

Zwraca zapotrzebowanie dla danego węzła.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `node::Int` - indeks węzła

# Zwraca
- `T` - zapotrzebowanie węzła (ujemne dla źródeł, dodatnie dla ujść)
"""
function get_node_demand(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int) where {T<:Real}
    return problem.node_demand[node]
end


"""
    get_nodes_demand_vector(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Zwraca wektor zapotrzebowań wszystkich węzłów.
"""
function get_nodes_demand_vector(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.node_demand
end


"""
    get_edge_lower_bound_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Zwraca macierz dolnych ograniczeń przepływu na krawędziach.
"""
function get_edge_lower_bound_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.edge_lower_bound
end


"""
    get_edge_capacity_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Zwraca macierz przepustowości krawędzi (górnych ograniczeń przepływu).
"""
function get_edge_capacity_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.edge_capacity
end


"""
    get_edge_cost_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Zwraca macierz kosztów jednostkowych krawędzi.
"""
function get_edge_cost_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.edge_cost
end


"""
    set_node_demand!(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int, demand::T) where {T<:Real}

Ustawia zapotrzebowanie dla pojedynczego węzła.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `node::Int` - indeks węzła
- `demand::T` - zapotrzebowanie (ujemne dla źródeł, dodatnie dla ujść)

# Przykład
```julia
set_node_demand!(problem, 1, -10.0)  # węzeł 1 jest źródłem o mocy 10
set_node_demand!(problem, 5, 10.0)   # węzeł 5 jest ujściem o mocy 10
```
"""
function set_node_demand!(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int, demand::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= node <= n)
        throw(ArgumentError("Node index out of range: node=$node, graph has $n vertices"))
    end
    problem.node_demand[node] = demand
    return nothing
end


"""
    set_nodes_demands!(problem::NonzeroLowerBoundsMCFProblem{T}, demands::AbstractVector{T}) where {T<:Real}

Ustawia zapotrzebowania dla wszystkich węzłów jednocześnie.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `demands::AbstractVector{T}` - wektor zapotrzebowań o długości równej liczbie wierzchołków
"""
function set_nodes_demands!(problem::NonzeroLowerBoundsMCFProblem{T}, demands::AbstractVector{T}) where {T<:Real}
    n = nv(problem.graph)
    if length(demands) != n
        throw(ArgumentError("Demands vector length must match number of vertices: length=$(length(demands)), graph has $n vertices"))
    end
    problem.node_demand .= demands
    return nothing
end


"""
    set_edge_lower_bound!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, lower_bound::T) where {T<:Real}

Ustawia dolne ograniczenie przepływu dla pojedynczej krawędzi.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `lower_bound::T` - dolne ograniczenie przepływu
"""
function set_edge_lower_bound!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, lower_bound::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_lower_bound[from, to] = lower_bound
    return nothing
end


"""
    set_edges_lower_bounds!(problem::NonzeroLowerBoundsMCFProblem{T}, lower_bounds::AbstractMatrix{T}) where {T<:Real}

Ustawia dolne ograniczenia przepływu dla wszystkich krawędzi za pomocą macierzy.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `lower_bounds::AbstractMatrix{T}` - macierz nxn dolnych ograniczeń
"""
function set_edges_lower_bounds!(problem::NonzeroLowerBoundsMCFProblem{T}, lower_bounds::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(lower_bounds, 1) != n || size(lower_bounds, 2) != n
        throw(ArgumentError("Lower bounds matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.edge_lower_bound .= lower_bounds
    return nothing
end


"""
    set_edge_capacity!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Ustawia przepustowość (górne ograniczenie przepływu) dla pojedynczej krawędzi.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `capacity::T` - przepustowość krawędzi
"""
function set_edge_capacity!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_capacity[from, to] = capacity
    return nothing
end


"""
    set_edges_capacities!(problem::NonzeroLowerBoundsMCFProblem{T}, capacities::AbstractMatrix{T}) where {T<:Real}

Ustawia przepustowości wszystkich krawędzi za pomocą macierzy.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `capacities::AbstractMatrix{T}` - macierz nxn przepustowości
"""
function set_edges_capacities!(problem::NonzeroLowerBoundsMCFProblem{T}, capacities::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(capacities, 1) != n || size(capacities, 2) != n
        throw(ArgumentError("Capacities matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.edge_capacity .= capacities
    return nothing
end


"""
    set_edge_cost!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, cost::T) where {T<:Real}

Ustawia koszt jednostkowy dla pojedynczej krawędzi.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `cost::T` - koszt jednostkowy przepływu przez krawędź
"""
function set_edge_cost!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, cost::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_cost[from, to] = cost
    return nothing
end


"""
    set_edges_costs!(problem::NonzeroLowerBoundsMCFProblem{T}, costs::AbstractMatrix{T}) where {T<:Real}

Ustawia koszty jednostkowe wszystkich krawędzi za pomocą macierzy.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `costs::AbstractMatrix{T}` - macierz n×n kosztów jednostkowych
"""
function set_edges_costs!(problem::NonzeroLowerBoundsMCFProblem{T}, costs::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(costs, 1) != n || size(costs, 2) != n
        throw(ArgumentError("Costs matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.edge_cost .= costs
    return nothing
end


"""
    add_edge_nzlb!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, lower_bound::T, capacity::T, cost::T) where {T<:Real}

Dodaje krawędź do problemu przepływu wraz z jej dolnym ograniczeniem, przepustowością i kosztem.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego
- `to::Int` - indeks węzła docelowego
- `lower_bound::T` - dolne ograniczenie przepływu
- `capacity::T` - przepustowość krawędzi (górne ograniczenie)
- `cost::T` - koszt jednostkowy przepływu

# Przykład
```julia
add_edge_nzlb!(problem, 1, 2, 5.0, 15.0, 3.0)
```
"""
function add_edge_nzlb!(problem::NonzeroLowerBoundsMCFProblem{T}, from::Int, to::Int, lower_bound::T, capacity::T, cost::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    add_edge!(problem.graph, from, to)
    problem.edge_lower_bound[from, to] = lower_bound
    problem.edge_capacity[from, to] = capacity
    problem.edge_cost[from, to] = cost
    return nothing
end


"""
    get_source(problem::NonzeroLowerBoundsMCFProblem)

Zwraca indeks węzła źródłowego.
"""
get_source(problem::NonzeroLowerBoundsMCFProblem) = problem.source


"""
    get_sink(problem::NonzeroLowerBoundsMCFProblem)

Zwraca indeks węzła ujściowego.
"""
get_sink(problem::NonzeroLowerBoundsMCFProblem) = problem.sink


"""
    set_source!(problem::NonzeroLowerBoundsMCFProblem, source::Int)

Ustawia węzeł źródłowy problemu.
"""
set_source!(problem::NonzeroLowerBoundsMCFProblem, source::Int) = (problem.source = source)


"""
    set_sink!(problem::NonzeroLowerBoundsMCFProblem, sink::Int)

Ustawia węzeł ujściowy problemu.
"""
set_sink!(problem::NonzeroLowerBoundsMCFProblem, sink::Int) = (problem.sink = sink)


"""
    compute_nonzero_lower_bounds_mcf!(problem::NonzeroLowerBoundsMCFProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Rozwiązuje problem minimum cost flow z niezerowymi dolnymi ograniczeniami używając programowania liniowego z JuMP i GLPK.

# Argumenty
- `problem::NonzeroLowerBoundsMCFProblem{T}` - problem do rozwiązania
- `source::Union{Int, Nothing}` - opcjonalny węzeł źródłowy (nadpisuje wartość w problemie)
- `sink::Union{Int, Nothing}` - opcjonalny węzeł ujściowy (nadpisuje wartość w problemie)

# Zwraca
- `(total_cost, flow)` - krotka zawierająca:
  - `total_cost` - całkowity koszt optymalnego przepływu
  - `flow` - macierz przepływów na krawędziach

# Przykład
```julia
problem = NonzeroLowerBoundsMCFProblem{Float64}(5)
add_edge_nzlb!(problem, 1, 2, 5.0, 15.0, 3.0)
add_edge_nzlb!(problem, 2, 5, 0.0, 20.0, 2.0)
set_node_demand!(problem, 1, -20.0)
set_node_demand!(problem, 5, 20.0)

cost, flow = compute_nonzero_lower_bounds_mcf!(problem, 1, 5)
println("Optymalny koszt: ", cost)
```
"""
function compute_nonzero_lower_bounds_mcf!(problem::NonzeroLowerBoundsMCFProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}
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
    
    n = nv(problem.graph)
    
    model = Model(GLPK.Optimizer)
    set_silent(model)
    
    @variable(model, problem.edge_lower_bound[i,j] <= flow[i=1:n, j=1:n] <= problem.edge_capacity[i,j])
    
    @objective(model, Min, sum(problem.edge_cost[i,j] * flow[i,j] for i in 1:n for j in 1:n))
    
    for i in 1:n
        @constraint(model, 
            sum(flow[i,j] for j in 1:n) - sum(flow[j,i] for j in 1:n) == problem.node_demand[i]
        )
    end
    
    optimize!(model)
    
    total_cost = objective_value(model)
    flow_solution = value.(flow)
    
    return total_cost, flow_solution
end