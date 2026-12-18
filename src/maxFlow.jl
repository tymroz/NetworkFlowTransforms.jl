using Graphs
using GraphsFlows
using SparseArrays


"""
    MaxFlowProblem{T<:Real}

Structure representing the maximum flow problem.

# Fields
- `graph::DiGraph` - directed graph
- `capacity_matrix::SparseMatrixCSC{T,Int}` - edge capacity matrix
- `source::Int` - index of the source node
- `sink::Int` - index of the sink node

# Example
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

Construct an empty maximum flow problem with the given number of vertices.

# Arguments
- `nr_of_vertices::Int` - number of vertices in the graph

# Returns
- `MaxFlowProblem{T}` - a new problem with an empty graph and a zeroed capacity matrix
"""
function MaxFlowProblem{T}(nr_of_vertices::Int) where {T<:Real}
    MaxFlowProblem{T}(DiGraph(nr_of_vertices), spzeros(T, nr_of_vertices, nr_of_vertices))
end


"""
    add_edge_mf!(problem::MaxFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Add an edge to the maximum flow problem together with its capacity.

# Arguments
- `problem::MaxFlowProblem{T}` - the flow problem
- `from::Int` - index of the tail node
- `to::Int` - index of the head node
- `capacity::T` - edge capacity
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

Return the graph of the problem.
"""
function get_problem_graph(problem::MaxFlowProblem{T}) where {T<:Real}
    return problem.graph
end

"""
    get_capacity_matrix(problem::MaxFlowProblem{T}) where {T<:Real}

Return the edge capacity matrix.
"""
function get_capacity_matrix(problem::MaxFlowProblem{T}) where {T<:Real}
    return problem.capacity_matrix
end


"""
    set_edge_capacity!(problem::MaxFlowProblem{T}, from::Int, to::Int, capacity::T) where {T<:Real}

Set the capacity of a single edge.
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

Set the capacities of all edges using a matrix.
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

Return the index of the source node.
"""
get_source(problem::MaxFlowProblem) = problem.source

""" 
    get_sink(problem::MaxFlowProblem)

Return the index of the sink node.
"""
get_sink(problem::MaxFlowProblem) = problem.sink


""" 
    set_source!(problem::MaxFlowProblem, source::Int)

Set the source node of the problem.
"""
set_source!(problem::MaxFlowProblem, source::Int) = (problem.source = source)


""" 
    set_sink!(problem::MaxFlowProblem, sink::Int)

Set the sink node of the problem.
"""
set_sink!(problem::MaxFlowProblem, sink::Int) = (problem.sink = sink)


"""
    compute_max_flow!(problem::MaxFlowProblem{T}, source::Union{Int, Nothing} = nothing, sink::Union{Int, Nothing} = nothing) where {T<:Real}

Compute the maximum flow for the given problem.

# Arguments
- `problem::MaxFlowProblem{T}` - the flow problem to solve
- `source::Union{Int, Nothing}` - optional source node (overrides the value stored in the problem)
- `sink::Union{Int, Nothing}` - optional sink node (overrides the value stored in the problem)

# Returns
- `(max_flow, flow_matrix)` - a tuple containing the maximum flow value and the matrix of edge flows

# Notes
- The computation uses the Edmonds-Karp implementation from `GraphsFlows.jl`.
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