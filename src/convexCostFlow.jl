using JuMP
using DataStructures: PriorityQueue, dequeue!
using Graphs
using SparseArrays


"""
    ConvexCostFlowProblem{T<:Real}

Struktura reprezentująca problem convex cost flow.

# Pola
- `graph::DiGraph` - graf skierowany reprezentujący sieć
- `node_demand::AbstractVector{T}` - wektor zapotrzebowań węzłów (dodatnie = źródła, ujemne = ujścia)
- `edge_capacity::SparseMatrixCSC{T,Int}` - macierz przepustowości krawędzi
- `edge_cost_functions::Matrix{Union{Function,Nothing}}` - macierz wypukłych funkcji kosztu dla każdej krawędzi
- `source::Int` - węzeł źródłowy
- `sink::Int` - węzeł ujściowy

# Przykład
```julia
problem = ConvexCostFlowProblem{Float64}(5)
add_edge_ccf!(problem, 1, 2, 10.0, x -> x^2 + 2x)
set_node_demand!(problem, 1, 5.0)
```
"""
mutable struct ConvexCostFlowProblem{T<:Real}
    graph::DiGraph
    node_demand::AbstractVector{T}
    edge_capacity::SparseMatrixCSC{T,Int}
    edge_cost_functions::Matrix{Union{Function,Nothing}}
    source::Int
    sink::Int
    
    function ConvexCostFlowProblem{T}(graph::DiGraph, node_demand::AbstractVector{T}, edge_capacity::SparseMatrixCSC{T,Int}, edge_cost_functions::Matrix{Union{Function,Nothing}}) where {T<:Real}
        n = nv(graph)
        if length(node_demand) != n
            throw(ArgumentError("node_demand length must match number of vertices: length=$(length(node_demand)), graph has $n vertices"))
        end
        if size(edge_capacity, 1) != n || size(edge_capacity, 2) != n
            throw(ArgumentError("edge_capacity must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_cost_functions, 1) != n || size(edge_cost_functions, 2) != n
            throw(ArgumentError("edge_cost_functions must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, node_demand, edge_capacity, edge_cost_functions, 0, 0)
    end

    function ConvexCostFlowProblem{T}(graph::DiGraph, node_demand::AbstractVector{T}, edge_capacity::AbstractMatrix{T}, edge_cost_functions::Matrix{Union{Function,Nothing}}) where {T<:Real}
        n = nv(graph)
        if length(node_demand) != n
            throw(ArgumentError("node_demand length must match number of vertices: length=$(length(node_demand)), graph has $n vertices"))
        end
        if size(edge_capacity, 1) != n || size(edge_capacity, 2) != n
            throw(ArgumentError("edge_capacity must be a $n x $n matrix matching number of vertices ($n)"))
        end
        if size(edge_cost_functions, 1) != n || size(edge_cost_functions, 2) != n
            throw(ArgumentError("edge_cost_functions must be a $n x $n matrix matching number of vertices ($n)"))
        end
        new(graph, node_demand, sparse(edge_capacity), edge_cost_functions, 0, 0)
    end
end


"""
    ConvexCostFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}

Konstruktor tworzący pusty problem convex cost flow z zadaną liczbą wierzchołków.

# Argumenty
- `nr_of_vertices::Int` - liczba wierzchołków w grafie

# Zwraca
- `ConvexCostFlowProblem{T}` - nowy problem z pustym grafem i wyzerowanymi parametrami

# Przykład
```julia
problem = ConvexCostFlowProblem{Float64}(10)
```
"""
function ConvexCostFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}
    ConvexCostFlowProblem{T}(
        DiGraph(nr_of_vertices),
        zeros(T, nr_of_vertices),
        spzeros(T, nr_of_vertices, nr_of_vertices),
        Matrix{Union{Function,Nothing}}(nothing, nr_of_vertices, nr_of_vertices)
    )
end


"""
    get_problem_graph(problem::ConvexCostFlowProblem{T}) where {T<:Real}

Zwraca graf problemu.
"""
function get_problem_graph(problem::ConvexCostFlowProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_node_demand(problem::ConvexCostFlowProblem{T}, node::Int) where {T<:Real}

Zwraca zapotrzebowanie dla danego węzła.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `node::Int` - indeks węzła

# Zwraca
- `T` - zapotrzebowanie węzła (dodatnie dla źródeł, ujemne dla ujść)
"""
function get_node_demand(problem::ConvexCostFlowProblem{T}, node::Int) where {T<:Real}
    return problem.node_demand[node]
end


"""
    get_nodes_demand_vector(problem::ConvexCostFlowProblem{T}) where {T<:Real}

Zwraca wektor zapotrzebowań wszystkich węzłów.
"""
function get_nodes_demand_vector(problem::ConvexCostFlowProblem{T}) where {T<:Real}
    return problem.node_demand
end


"""
    get_edge_capacity_matrix(problem::ConvexCostFlowProblem{T}) where {T<:Real}

Zwraca macierz przepustowości krawędzi.
"""
function get_edge_capacity_matrix(problem::ConvexCostFlowProblem{T}) where {T<:Real}
    return problem.edge_capacity
end

"""
    get_edge_capacity(problem::ConvexCostFlowProblem{T}, from::Int, to::Int) where {T<:Real}

Zwraca przepustowość dla danej krawędzi.
"""
function get_edge_capacity(problem::ConvexCostFlowProblem{T}, from::Int, to::Int) where {T<:Real}
    return problem.edge_capacity[from, to]
end


"""
    get_edge_cost_function(problem::ConvexCostFlowProblem{T}, from::Int, to::Int) where {T<:Real}

Zwraca funkcję kosztu dla danej krawędzi.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi

# Zwraca
- `Union{Function,Nothing}` - funkcja kosztu lub nothing jeśli krawędź nie istnieje
"""
function get_edge_cost_function(problem::ConvexCostFlowProblem{T}, from::Int, to::Int) where {T<:Real}
    return problem.edge_cost_functions[from, to]
end


"""
    get_edge_cost_functions_matrix(problem::ConvexCostFlowProblem{T}) where {T<:Real}

Zwraca macierz funkcji kosztów krawędzi.
"""
function get_edge_cost_functions_matrix(problem::ConvexCostFlowProblem{T}) where {T<:Real}
    return problem.edge_cost_functions
end


"""
    set_node_demand!(problem::ConvexCostFlowProblem{T}, node::Int, demand::T) where {T<:Real}

Ustawia zapotrzebowanie dla pojedynczego węzła.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `node::Int` - indeks węzła
- `demand::T` - zapotrzebowanie (ujemne dla źródeł, dodatnie dla ujść)

# Przykład
```julia
set_node_demand!(problem, 1, -10.0)  # węzeł 1 jest źródłem o mocy 10
set_node_demand!(problem, 5, 10.0) # węzeł 5 jest ujściem o mocy 10
```
"""
function set_node_demand!(problem::ConvexCostFlowProblem{T}, node::Int, demand::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= node <= n)
        throw(ArgumentError("Node index out of range: node=$node, graph has $n vertices"))
    end
    problem.node_demand[node] = demand
    return nothing
end


"""
    set_nodes_demands!(problem::ConvexCostFlowProblem{T}, demands::AbstractVector{T}) where {T<:Real}

Ustawia zapotrzebowania dla wszystkich węzłów jednocześnie.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `demands::AbstractVector{T}` - wektor zapotrzebowań o długości równej liczbie wierzchołków
"""
function set_nodes_demands!(problem::ConvexCostFlowProblem{T}, demands::AbstractVector{T}) where {T<:Real}
    n = nv(problem.graph)
    if length(demands) != n
        throw(ArgumentError("Demands vector length must match number of vertices: length=$(length(demands)), graph has $n vertices"))
    end
    problem.node_demand .= demands
    return nothing
end


"""
    set_edge_capacity!(problem::ConvexCostFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Ustawia przepustowość dla pojedynczej krawędzi.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `capacity::T` - przepustowość krawędzi
"""
function set_edge_capacity!(problem::ConvexCostFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_capacity[from, to] = capacity
    return nothing
end


"""
    set_edges_capacities!(problem::ConvexCostFlowProblem{T}, capacities::AbstractMatrix{T}) where {T<:Real}

Ustawia przepustowości wszystkich krawędzi za pomocą macierzy.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `capacities::AbstractMatrix{T}` - macierz n×n przepustowości
"""
function set_edges_capacities!(problem::ConvexCostFlowProblem{T}, capacities::AbstractMatrix{T}) where {T<:Real}
    n = nv(problem.graph)
    if size(capacities, 1) != n || size(capacities, 2) != n
        throw(ArgumentError("Capacities matrix must be a $n x $n matrix matching number of vertices ($n)"))
    end
    problem.edge_capacity .= capacities
    return nothing
end


"""
    set_edge_cost_function!(problem::ConvexCostFlowProblem{T}, from::Int, to::Int, cost_func::Function) where {T<:Real}

Ustawia wypukłą funkcję kosztu dla pojedynczej krawędzi.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego krawędzi
- `to::Int` - indeks węzła docelowego krawędzi
- `cost_func::Function` - wypukła funkcja kosztu zależna od przepływu

# Przykład
```julia
set_edge_cost_function!(problem, 1, 2, x -> x^2 + 3x + 1)
```
"""
function set_edge_cost_function!(problem::ConvexCostFlowProblem{T}, from::Int, to::Int, cost_func::Function) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    problem.edge_cost_functions[from, to] = cost_func
    return nothing
end


"""
    add_edge_ccf!(problem::ConvexCostFlowProblem{T}, from::Int, to::Int, capacity::T, cost_func::Function) where {T<:Real}

Dodaje krawędź do problemu przepływu wraz z jej przepustowością i wypukłą funkcją kosztu.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu
- `from::Int` - indeks węzła źródłowego
- `to::Int` - indeks węzła docelowego
- `capacity::T` - przepustowość krawędzi
- `cost_func::Function` - wypukła funkcja kosztu zależna od przepływu

# Przykład
```julia
add_edge_ccf!(problem, 1, 2, 15.0, x -> 2x^2 + x)
```
"""
function add_edge_ccf!(problem::ConvexCostFlowProblem{T}, from::Int, to::Int, capacity::T, cost_func::Function) where {T<:Real}
    n = nv(problem.graph)
    if !(1 <= from <= n) || !(1 <= to <= n)
        throw(ArgumentError("Vertex indices out of range: from=$from, to=$to, graph has $n vertices"))
    end
    add_edge!(problem.graph, from, to)
    problem.edge_capacity[from, to] = capacity
    problem.edge_cost_functions[from, to] = cost_func
    return nothing
end


"""
    get_source(problem::ConvexCostFlowProblem)

Zwraca indeks węzła źródłowego.
"""
get_source(problem::ConvexCostFlowProblem) = problem.source


"""
    get_sink(problem::ConvexCostFlowProblem)

Zwraca indeks węzła ujściowego.
"""
get_sink(problem::ConvexCostFlowProblem) = problem.sink


"""
    set_source!(problem::ConvexCostFlowProblem, source::Int)

Ustawia węzeł źródłowy problemu.
"""
set_source!(problem::ConvexCostFlowProblem, source::Int) = (problem.source = source)


"""
    set_sink!(problem::ConvexCostFlowProblem, sink::Int)

Ustawia węzeł ujściowy problemu.
"""
set_sink!(problem::ConvexCostFlowProblem, sink::Int) = (problem.sink = sink)


"""
    compute_convex_cost_flow!(problem::ConvexCostFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Oblicza convex cost flow dla zadanego problemu używając algorytmu capacity-scaling.

# Argumenty
- `problem::ConvexCostFlowProblem{T}` - problem przepływu do rozwiązania
- `source::Union{Int, Nothing}` - opcjonalny węzeł źródłowy (nadpisuje wartość w problemie)
- `sink::Union{Int, Nothing}` - opcjonalny węzeł ujściowy (nadpisuje wartość w problemie)

# Zwraca
- `(flow_cost, flow)` - krotka zawierająca:
  - `flow_cost` - całkowity koszt optymalnego przepływu
  - `flow` - macierz przepływów na krawędziach

# Przykład
```julia
cost, flow_matrix = compute_convex_cost_flow!(problem, 1, 5)
println("Optymalny koszt: ", cost)
```
"""
function compute_convex_cost_flow!(problem::ConvexCostFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}
    if source !== nothing
        set_source!(problem, source)
    else
        source = get_source(problem)
    end
    if sink !== nothing
        set_sink!(problem, sink)
    else
        sink = get_sink(problem)
    end

    n = nv(problem.graph)
    flow = zeros(T, n, n)
    rem = copy(problem.node_demand)

    eps = 1e-8
    function marginal_cost(i::Int, j::Int, x::T)
        f = problem.edge_cost_functions[i, j]
        if f === nothing
            return zero(T)
        end
        return (f(x + eps) - f(x)) / eps
    end

    function residual_capacity(i::Int, j::Int)
        if has_edge(problem.graph, i, j)
            cap = problem.edge_capacity[i, j] - flow[i, j]
            return max(zero(T), cap)
        else
            if flow[j, i] > 0
                return flow[j, i]
            else
                return zero(T)
            end
        end
    end

    maxcap = 0.0
    for i in 1:n, j in 1:n
        maxcap = max(maxcap, float(problem.edge_capacity[i, j]))
    end
    if maxcap <= 0.0
        return 0.0, flow
    end

    delta = 2.0 ^ floor(Int, log2(maxcap))

    function shortest_path_with_weights(src::Int, allowed_cap::Float64)
        dist = fill(typemax(Float64), n)
        prev = fill(-1, n)
        dist[src] = 0.0
        pq = PriorityQueue{Int, Float64}()
        pq[src] = 0.0
        while !isempty(pq)
            u = dequeue!(pq)
            du = dist[u]
            for v in 1:n
                rc = residual_capacity(u, v)
                if rc >= allowed_cap && (has_edge(problem.graph, u, v) || flow[v,u] > 0)
                    w = 0.0
                    if has_edge(problem.graph, u, v)
                        w = Float64(marginal_cost(u, v, flow[u, v]))
                    else
                        if flow[v, u] > 0
                            left = max(flow[v, u] - eps, 0.0)
                            w = -Float64(marginal_cost(v, u, left))
                        else
                            continue
                        end
                    end
                    nd = du + w
                    if nd < dist[v]
                        dist[v] = nd
                        prev[v] = u
                        pq[v] = nd
                    end
                end
            end
        end
        return dist, prev
    end

    function extract_path_and_bottleneck(prev, t)
        path = Int[]
        v = t
        while v != -1 && prev[v] != -1
            push!(path, v)
            v = prev[v]
        end
        if v == -1
            return Int[], 0.0
        end
        push!(path, v)
        reverse!(path)
        b = Inf
        for k in 1:(length(path)-1)
            u = path[k]; v = path[k+1]
            b = min(b, float(residual_capacity(u, v)))
        end
        return path, b
    end

    while delta >= 1.0
        progress = true
        while progress
            progress = false
            supply_nodes = Int[]
            demand_nodes = Int[]
            for i in 1:n
                if rem[i] < -1e-12 && -rem[i] >= delta
                    push!(supply_nodes, i)
                elseif rem[i] > 1e-12 && rem[i] >= delta
                    push!(demand_nodes, i)
                end
            end
            if isempty(supply_nodes) || isempty(demand_nodes)
                break
            end

            for s in supply_nodes
                dist, prev = shortest_path_with_weights(s, delta)
                best_t = -1
                best_dist = typemax(Float64)
                for t in demand_nodes
                    if dist[t] < best_dist
                        best_dist = dist[t]
                        best_t = t
                    end
                end
                if best_t == -1 || best_dist == typemax(Float64)
                    continue
                end
                path, bott = extract_path_and_bottleneck(prev, best_t)
                if isempty(path) || bott < delta - 1e-12
                    continue
                end
                send = min(float(-rem[s]), float(rem[best_t]))
                send = min(send, bott)
                if send < delta * 0.5
                    continue
                end
                for k in 1:(length(path)-1)
                    u = path[k]; v = path[k+1]
                    if has_edge(problem.graph, u, v)
                        flow[u, v] += send
                    else
                        flow[v, u] -= send
                    end
                end
                rem[s] += send
                rem[best_t] -= send
                progress = true
                break
            end
        end
        delta = delta / 2.0
    end

    total_cost = zero(Float64)
    for i in 1:n, j in 1:n
        if has_edge(problem.graph, i, j) && problem.edge_cost_functions[i, j] !== nothing
            total_cost += Float64(problem.edge_cost_functions[i, j](flow[i, j]))
        end
    end

    return total_cost, flow
end