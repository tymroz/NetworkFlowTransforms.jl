using GLPK
using Graphs
using GraphsFlows
using SparseArrays


"""
    MinCostFlowProblem{T<:Real}

Structure representing the minimum cost flow problem.

# Fields
- `graph::DiGraph` - directed graph representing the network
- `node_demand::AbstractVector{T}` - vector of node demands (positive = sources, negative = sinks)
- `edge_capacity::SparseMatrixCSC{T,Int}` - edge capacity matrix
- `edge_cost::SparseMatrixCSC{T,Int}` - matrix of unit edge costs
- `source::Int` - source node
- `sink::Int` - sink node

# Example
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

Construct an empty minimum cost flow problem with the given number of vertices.

# Arguments
- `nr_of_vertices::Int` - number of vertices in the graph

# Returns
- `MinCostFlowProblem{T}` - a new problem with an empty graph and zeroed parameters

# Example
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

Return the graph of the problem.
"""
function get_problem_graph(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_node_demand(problem::MinCostFlowProblem{T}, node::Int) where {T<:Real}

Return the demand of the given node.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `node::Int` - node index

# Returns
- `T` - node demand (positive for sources, negative for sinks)
"""
function get_node_demand(problem::MinCostFlowProblem{T}, node::Int) where {T<:Real}
    return problem.node_demand[node]
end


"""
    get_nodes_demand_vector(problem::MinCostFlowProblem{T}) where {T<:Real}

Return the vector of demands of all nodes.
"""
function get_nodes_demand_vector(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.node_demand
end


"""
    get_edge_capacity_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}

Return the edge capacity matrix.
"""
function get_edge_capacity_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.edge_capacity
end


"""
    get_edge_cost_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}

Return the matrix of unit edge costs.
"""
function get_edge_cost_matrix(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.edge_cost
end


"""
    set_node_demand!(problem::MinCostFlowProblem{T}, node::Int, demand::T) where {T<:Real}

Set the demand of a single node.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `node::Int` - node index
- `demand::T` - demand (negative for sources, positive for sinks)

# Example
```julia
set_node_demand!(problem, 1, -10.0)  # node 1 is a source with supply 10
set_node_demand!(problem, 5, 10.0) # node 5 is a sink with demand 10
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

Set the demands of all nodes at once.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `demands::AbstractVector{T}` - vector of demands whose length equals the number of vertices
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

Set the capacity of a single edge.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `from::Int` - index of the edge's tail node
- `to::Int` - index of the edge's head node
- `capacity::T` - edge capacity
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

Set the capacities of all edges using a matrix.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `capacities::AbstractMatrix{T}` - n×n capacity matrix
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

Set the unit cost of a single edge.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `from::Int` - index of the edge's tail node
- `to::Int` - index of the edge's head node
- `cost::T` - unit cost of flow along the edge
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

Set the unit costs of all edges using a matrix.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `costs::AbstractMatrix{T}` - n×n matrix of unit costs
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

Add an edge to the flow problem together with its capacity and cost.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem
- `from::Int` - index of the tail node
- `to::Int` - index of the head node
- `capacity::T` - edge capacity
- `cost::T` - unit flow cost

# Example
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

Return the index of the source node.
"""
get_source(problem::MinCostFlowProblem) = problem.source


"""
    get_sink(problem::MinCostFlowProblem)

Return the index of the sink node.
"""
get_sink(problem::MinCostFlowProblem) = problem.sink


"""
    set_source!(problem::MinCostFlowProblem, source::Int)

Set the source node of the problem.
"""
set_source!(problem::MinCostFlowProblem, source::Int) = (problem.source = source)


"""
    set_sink!(problem::MinCostFlowProblem, sink::Int)

Set the sink node of the problem.
"""
set_sink!(problem::MinCostFlowProblem, sink::Int) = (problem.sink = sink)


"""
    compute_min_cost_flow!(problem::MinCostFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Compute a minimum cost flow for the given problem using the GLPK solver.

# Arguments
- `problem::MinCostFlowProblem{T}` - the flow problem to solve
- `source::Union{Int, Nothing}` - optional source node (overrides the value stored in the problem)
- `sink::Union{Int, Nothing}` - optional sink node (overrides the value stored in the problem)

# Returns
- `(flow_cost, flow)` - a tuple containing:
  - `flow_cost` - total cost of the optimal flow
  - `flow` - matrix of edge flows

# Example
```julia
cost, flow_matrix = compute_min_cost_flow!(problem, 1, 5)
println("Optimal cost: ", cost)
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