using Graphs
using GraphsMatching


"""
    BipartiteCardinalityMatchingProblem{T<:Real}

Structure representing the maximum cardinality bipartite matching problem.

# Fields
- `graph::DiGraph` - directed bipartite graph

# Example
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

Construct an empty bipartite matching problem with the given number of vertices.

# Arguments
- `n::Int` - number of vertices in the graph

# Returns
- `BipartiteCardinalityMatchingProblem{T}` - a new problem with an empty bipartite graph
"""
function BipartiteCardinalityMatchingProblem{T}(n::Int) where {T<:Real}
    BipartiteCardinalityMatchingProblem{T}( DiGraph(n) )
end


"""
    add_edge_between_partitions!(problem::BipartiteCardinalityMatchingProblem{T}, from::Int, to::Int) where {T<:Real}

Add an edge between the partitions of the bipartite graph.

# Arguments
- `problem::BipartiteCardinalityMatchingProblem{T}` - the matching problem
- `from::Int` - index of a vertex from the first partition
- `to::Int` - index of a vertex from the second partition

# Returns
- `BipartiteCardinalityMatchingProblem{T}` - the modified problem

# Notes
- The function checks whether adding the edge preserves the bipartiteness of the graph.
- If the edge would break bipartiteness, it is removed and an `ArgumentError` is thrown.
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

Return the graph of the problem.
"""
function get_problem_graph(problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    compute_matching!(problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}

Compute a maximum matching for the given bipartite graph.

# Arguments
- `problem::BipartiteCardinalityMatchingProblem{T}` - the matching problem to solve

# Returns
- `(weight, matching)` - a tuple containing the matching weight and the matching vector for the left partition

# Notes
- The computation uses the Hungarian algorithm from `GraphsMatching.jl`.
- The graph must be bipartite, otherwise an `ArgumentError` is thrown.
- For an empty graph the pair `(0, Int[])` is returned.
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