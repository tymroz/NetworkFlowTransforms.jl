using JuMP
using GLPK
using Graphs


"""
    MaximumWeightClosureProblem{T<:Real}

Structure representing the maximum weight closure problem.

# Fields
- `graph::DiGraph` - directed graph
- `weights::Dict{Int, T}` - dictionary of node weights
- `sum_of_all_positive_weights::T` - sum of all positive weights

# Example
```julia
problem = MaximumWeightClosureProblem{Float64}(4)
set_weight!(problem, 1, 10.0)
set_weight!(problem, 2, -5.0)
add_edge_mwc!(problem, 1, 2)
weight, closure = compute_max_weight_closure!(problem)
```
"""
mutable struct MaximumWeightClosureProblem{T<:Real}
    graph::DiGraph
    weights::Dict{Int, T}
    sum_of_all_positive_weights::T

    function MaximumWeightClosureProblem{T}(graph::DiGraph, weights::Dict{Int, T}, sum_of_all_positive_weights::T) where {T<:Real}
        new(graph, weights, sum_of_all_positive_weights)
    end

    function MaximumWeightClosureProblem{T}(graph::DiGraph) where {T<:Real}
        MaximumWeightClosureProblem{T}(graph, Dict{Int, T}(), zero(T))
    end
end


"""
    MaximumWeightClosureProblem{T}(n::Int) where {T<:Real}

Construct an empty maximum weight closure problem with the given number of vertices.

# Arguments
- `n::Int` - number of vertices in the graph

# Returns
- `MaximumWeightClosureProblem{T}` - a new problem with an empty graph and an empty weight dictionary
"""
function MaximumWeightClosureProblem{T}(n::Int) where {T<:Real}
    MaximumWeightClosureProblem{T}(DiGraph(n))
end


"""
    get_problem_graph(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Return the graph of the problem.
"""
function get_problem_graph(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_weight(problem::MaximumWeightClosureProblem{T}, node::Int) where {T<:Real}

Return the weight of a single node.

# Arguments
- `problem::MaximumWeightClosureProblem{T}` - the weighted closure problem
- `node::Int` - node index

# Returns
- `T` - node weight (0 if the node has no weight assigned)
"""
function get_weight(problem::MaximumWeightClosureProblem{T}, node::Int) where {T<:Real}
    return get(problem.weights, node, zero(T))
end


"""
    get_nodes_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Return the dictionary of weights of all nodes.
"""
function get_nodes_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    return problem.weights
end


"""
    get_sum_of_all_positive_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Return the sum of all positive node weights.
"""
function get_sum_of_all_positive_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    return problem.sum_of_all_positive_weights
end


"""
    set_weight!(problem::MaximumWeightClosureProblem{T}, node::Int, weight::T) where {T<:Real}

Set the weight of a single node.

# Arguments
- `problem::MaximumWeightClosureProblem{T}` - the weighted closure problem
- `node::Int` - node index
- `weight::T` - node weight

# Returns
- `MaximumWeightClosureProblem{T}` - the modified problem

# Notes
- If the weight is positive, it is added to the sum of all positive weights.
"""
function set_weight!(problem::MaximumWeightClosureProblem{T}, node::Int, weight::T) where {T<:Real}
    problem.weights[node] = weight
    if weight > 0
        problem.sum_of_all_positive_weights += weight
    end
    
    return problem
end


"""
    set_nodes_weights!(problem::MaximumWeightClosureProblem{T}, weights::Dict{Int, T}) where {T<:Real}

Set the weights of multiple nodes using a dictionary.

# Arguments
- `problem::MaximumWeightClosureProblem{T}` - the weighted closure problem
- `weights::Dict{Int, T}` - dictionary mapping node indices to their weights

# Returns
- `MaximumWeightClosureProblem{T}` - the modified problem
"""
function set_nodes_weights!(problem::MaximumWeightClosureProblem{T}, weights::Dict{Int, T}) where {T<:Real}
    for (node, weight) in weights
        set_weight!(problem, node, weight)
    end
    return problem
end


"""
    add_edge_mwc!(problem::MaximumWeightClosureProblem{T}, u::Int, v::Int) where {T<:Real}

Add an edge to the maximum weight closure problem.

# Arguments
- `problem::MaximumWeightClosureProblem{T}` - the weighted closure problem
- `u::Int` - index of the tail node
- `v::Int` - index of the head node
"""
function add_edge_mwc!(problem::MaximumWeightClosureProblem{T}, u::Int, v::Int) where {T<:Real}
    add_edge!(get_problem_graph(problem), u, v)
end


"""
    compute_max_weight_closure!(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Compute a maximum weight closure for the given problem.

# Arguments
- `problem::MaximumWeightClosureProblem{T}` - the weighted closure problem to solve

# Returns
- `(closure_weight, closure_nodes)` - a tuple containing the closure weight and a vector of the nodes forming the closure

# Notes
- The computation uses the GLPK solver with an integer programming formulation.
- A closure is a set of nodes that contains all successors of every node in the set.
- For an empty graph the pair `(0, Int[])` is returned.
"""
function compute_max_weight_closure!(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    graph = get_problem_graph(problem)
    weights = get_nodes_weights(problem)

    if nv(graph) == 0
        return zero(T), Int[]
    end

    model = Model(GLPK.Optimizer)
    set_silent(model)

    @variable(model, x[1:nv(graph)], Bin)

    @objective(model, Max, sum(get_weight(problem, node) * x[node] for node in 1:nv(graph)))

    for u in 1:nv(graph)
        for v in outneighbors(graph, u)
            @constraint(model, x[u] <= x[v])
        end
    end

    optimize!(model)

    closure_nodes = [node for node in 1:nv(graph) if value(x[node]) > 0.5]
    if length(closure_nodes) > 0
        closure_weight = sum(get_weight(problem, node) for node in closure_nodes)
    else
        closure_weight = zero(T)
    end

    return closure_weight, closure_nodes
end