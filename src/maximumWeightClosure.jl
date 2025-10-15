mutable struct MaxWeightClosureProblem{T<:Real}
    graph::NetworkGraph{T}
    weights::Dict{Int, T}
    sum_of_all_positive_weights::T
    max_closure_weight::T
    max_closure::Vector{Int}
end

function MaxWeightClosureProblem{T}() where {T<:Real}
    MaxWeightClosureProblem{T}(
        NetworkGraph{T}(),
        Dict{Int, T}(),
        zero(T),
        zero(T),
        Int[]
    )
end

function set_weight!(problem::MaxWeightClosureProblem{T}, node::Int, weight::T) where {T<:Real}
    add_node!(problem.graph, node)
    problem.weights[node] = weight
    if weight > 0
        problem.sum_of_all_positive_weights += weight
    end
    
    return problem
end

function get_weight(problem::MaxWeightClosureProblem{T}, node::Int) where {T<:Real}
    return get(problem.weights, node, zero(T))
end

function get_max_closure(problem::MaxWeightClosureProblem{T}) where {T<:Real}
    return problem.max_closure
end

function get_max_closure_weight(problem::MaxWeightClosureProblem{T}) where {T<:Real}
    return problem.max_closure_weight
end

function get_sum_of_all_positive_weights(problem::MaxWeightClosureProblem{T}) where {T<:Real}
    return problem.sum_of_all_positive_weights
end

function compute_max_weight_closure!(problem::MaxWeightClosureProblem{T}) where {T<:Real}
    graph = problem.graph
    weights = problem.weights

    if isempty(graph.nodes)
        problem.max_closure = Int[]
        problem.max_closure_weight = zero(T)
        return zero(T)
    end

    model = Model(GLPK.Optimizer)
    set_silent(model)

    @variable(model, x[graph.nodes], Bin)

    @objective(model, Max, sum(weights[node] * x[node] for node in graph.nodes))

    for node in graph.nodes
        for edge in outgoing_edges(graph, node)
            @constraint(model, x[node] <= x[edge.to])
        end
    end

    optimize!(model)

    closure_nodes = [node for node in graph.nodes if value(x[node]) > 0.5]
    if length(closure_nodes) > 0
        closure_weight = sum(weights[node] for node in closure_nodes)
        problem.max_closure = sort(closure_nodes)
        problem.max_closure_weight = closure_weight
    else
        closure_weight = zero(T)
    end

    return closure_weight
end