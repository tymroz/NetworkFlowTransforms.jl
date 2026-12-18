using JuMP
using GLPK
using Graphs
using GraphsFlows
using SparseArrays


"""
    NonzeroLowerBoundsMCFProblem{T<:Real}

Structure representing the minimum cost flow problem with nonzero lower bounds on edge flows.

In the standard MCF problem the flow constraints are 0 ≤ f(i,j) ≤ u(i,j). In this problem
each edge (i,j) additionally has a lower bound l(i,j), so that l(i,j) ≤ f(i,j) ≤ u(i,j).

# Fields
- `graph::DiGraph` - directed graph representing the network
- `node_demand::AbstractVector{T}` - vector of node demands (negative = sources, positive = sinks)
- `edge_lower_bound::SparseMatrixCSC{T,Int}` - matrix of flow lower bounds l(i,j)
- `edge_capacity::SparseMatrixCSC{T,Int}` - matrix of flow upper bounds (capacities) u(i,j)
- `edge_cost::SparseMatrixCSC{T,Int}` - matrix of unit costs c(i,j)
- `source::Int` - source node
- `sink::Int` - sink node

# Example
```julia
problem = NonzeroLowerBoundsMCFProblem{Float64}(5)
add_edge_nzlb!(problem, 1, 2, 5.0, 15.0, 3.0)  # lower=5, upper=15, cost=3
set_node_demand!(problem, 1, -20.0)  # node 1 is a source
set_node_demand!(problem, 5, 20.0)   # node 5 is a sink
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

Construct an empty MCF problem with nonzero lower bounds and the given number of vertices.

# Arguments
- `nr_of_vertices::Int` - number of vertices in the graph

# Returns
- `NonzeroLowerBoundsMCFProblem{T}` - a new problem with an empty graph and zeroed parameters

# Example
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

Return the graph of the problem.
"""
function get_problem_graph(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_node_demand(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int) where {T<:Real}

Return the demand of the given node.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `node::Int` - node index

# Returns
- `T` - node demand (negative for sources, positive for sinks)
"""
function get_node_demand(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int) where {T<:Real}
    return problem.node_demand[node]
end


"""
    get_nodes_demand_vector(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Return the vector of demands of all nodes.
"""
function get_nodes_demand_vector(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.node_demand
end


"""
    get_edge_lower_bound_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Return the matrix of flow lower bounds on the edges.
"""
function get_edge_lower_bound_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.edge_lower_bound
end


"""
    get_edge_capacity_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Return the edge capacity matrix (flow upper bounds).
"""
function get_edge_capacity_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.edge_capacity
end


"""
    get_edge_cost_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Return the matrix of unit edge costs.
"""
function get_edge_cost_matrix(problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    return problem.edge_cost
end


"""
    set_node_demand!(problem::NonzeroLowerBoundsMCFProblem{T}, node::Int, demand::T) where {T<:Real}

Set the demand of a single node.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `node::Int` - node index
- `demand::T` - demand (negative for sources, positive for sinks)

# Example
```julia
set_node_demand!(problem, 1, -10.0)  # node 1 is a source with supply 10
set_node_demand!(problem, 5, 10.0)   # node 5 is a sink with demand 10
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

Set the demands of all nodes at once.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `demands::AbstractVector{T}` - vector of demands whose length equals the number of vertices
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

Set the flow lower bound of a single edge.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `from::Int` - index of the edge's tail node
- `to::Int` - index of the edge's head node
- `lower_bound::T` - flow lower bound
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

Set the flow lower bounds of all edges using a matrix.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `lower_bounds::AbstractMatrix{T}` - n×n matrix of lower bounds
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

Set the capacity (flow upper bound) of a single edge.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `from::Int` - index of the edge's tail node
- `to::Int` - index of the edge's head node
- `capacity::T` - edge capacity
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

Set the capacities of all edges using a matrix.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `capacities::AbstractMatrix{T}` - n×n capacity matrix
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

Set the unit cost of a single edge.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `from::Int` - index of the edge's tail node
- `to::Int` - index of the edge's head node
- `cost::T` - unit cost of flow along the edge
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

Set the unit costs of all edges using a matrix.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `costs::AbstractMatrix{T}` - n×n matrix of unit costs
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

Add an edge to the flow problem together with its lower bound, capacity and cost.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the flow problem
- `from::Int` - index of the tail node
- `to::Int` - index of the head node
- `lower_bound::T` - flow lower bound
- `capacity::T` - edge capacity (upper bound)
- `cost::T` - unit flow cost

# Example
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

Return the index of the source node.
"""
get_source(problem::NonzeroLowerBoundsMCFProblem) = problem.source


"""
    get_sink(problem::NonzeroLowerBoundsMCFProblem)

Return the index of the sink node.
"""
get_sink(problem::NonzeroLowerBoundsMCFProblem) = problem.sink


"""
    set_source!(problem::NonzeroLowerBoundsMCFProblem, source::Int)

Set the source node of the problem.
"""
set_source!(problem::NonzeroLowerBoundsMCFProblem, source::Int) = (problem.source = source)


"""
    set_sink!(problem::NonzeroLowerBoundsMCFProblem, sink::Int)

Set the sink node of the problem.
"""
set_sink!(problem::NonzeroLowerBoundsMCFProblem, sink::Int) = (problem.sink = sink)


"""
    compute_nonzero_lower_bounds_mcf!(problem::NonzeroLowerBoundsMCFProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Solve the minimum cost flow problem with nonzero lower bounds using linear programming with JuMP and GLPK.

# Arguments
- `problem::NonzeroLowerBoundsMCFProblem{T}` - the problem to solve
- `source::Union{Int, Nothing}` - optional source node (overrides the value stored in the problem)
- `sink::Union{Int, Nothing}` - optional sink node (overrides the value stored in the problem)

# Returns
- `(total_cost, flow)` - a tuple containing:
  - `total_cost` - total cost of the optimal flow
  - `flow` - matrix of edge flows

# Example
```julia
problem = NonzeroLowerBoundsMCFProblem{Float64}(5)
add_edge_nzlb!(problem, 1, 2, 5.0, 15.0, 3.0)
add_edge_nzlb!(problem, 2, 5, 0.0, 20.0, 2.0)
set_node_demand!(problem, 1, -20.0)
set_node_demand!(problem, 5, 20.0)

cost, flow = compute_nonzero_lower_bounds_mcf!(problem, 1, 5)
println("Optimal cost: ", cost)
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