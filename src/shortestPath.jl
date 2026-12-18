using Graphs
using SparseArrays


"""
    ShortestPathProblem{T<:Real}

Structure representing the shortest path problem in a directed graph.

# Fields
- `graph::DiGraph` - directed graph representing the network
- `weights::SparseMatrixCSC{T,Int}` - edge weight matrix (n×n)
- `source::Int` - source vertex
- `target::Int` - target vertex

# Example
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

Construct an empty shortest path problem with the given number of vertices.

# Arguments
- `nr_of_vertices::Int` - number of vertices in the graph

# Returns
- `ShortestPathProblem{T}` - a new problem with an empty graph and zeroed parameters

# Example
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


"""Return the graph associated with `problem`."""
function get_problem_graph(problem::ShortestPathProblem{T}) where {T<:Real}
    return problem.graph
end


"""Return the edge weight matrix associated with `problem`."""
function get_weights_matrix(problem::ShortestPathProblem{T}) where {T<:Real}
    return problem.weights
end


"""
    get_edge_weight(problem, from, to)

Return the weight of the edge (from -> to). Throws an `ArgumentError` if the indices are out of range.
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

Set the weight of an existing edge. Throws an `ArgumentError` if the edge does not exist or the indices are out of range.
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

Set the weight matrix for all edges. The matrix must be n×n.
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

Add a directed edge to the graph and set its weight.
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

Return the index of the source node.
"""
get_source(problem::ShortestPathProblem{T}) where {T<:Real} = problem.source


"""
    get_target(problem::ShortestPathProblem{T}) where {T<:Real}

Return the index of the target vertex.
"""
get_target(problem::ShortestPathProblem{T}) where {T<:Real} = problem.target


"""
    set_source!(problem::ShortestPathProblem{T}, source::Int) where {T<:Real}

Set the source vertex of the problem.
"""
set_source!(problem::ShortestPathProblem{T}, source::Int) where {T<:Real} = (problem.source = source)


"""
    set_target!(problem::ShortestPathProblem{T}, target::Int) where {T<:Real}

Set the target vertex of the problem.
"""
set_target!(problem::ShortestPathProblem{T}, target::Int) where {T<:Real} = (problem.target = target)


"""
    compute_shortest_path!(problem::ShortestPathProblem{T}, has_negative_edges::Bool, source::Union{Int, Nothing} = nothing, target::Union{Int, Nothing} = nothing) where {T<:Real}

Compute the shortest distance from `source` to `target` using Dijkstra's algorithm if all edge weights are nonnegative, or Bellman-Ford if the graph contains negative edge weights.

# Arguments
- `problem::ShortestPathProblem{T}` - problem defined by a graph and a weight matrix
- `has_negative_edges` - Boolean flag indicating whether the graph contains negative edge weights (`true` -> negative weights present, `false` -> all weights nonnegative)
- `source::Union{Int, Nothing}` - (optional) overrides the source vertex
- `target::Union{Int, Nothing}` - (optional) overrides the target vertex

# Returns
- the distance of type `T` from `source` to `target` (may be `Inf` if no path exists)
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
