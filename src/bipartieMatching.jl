mutable struct BipartieMatchingProblem{T<:Real}
    graph::NetworkGraph{T}
    left_partition::Vector{Int}
    right_partition::Vector{Int}
    matching::Dict{Int, Int}
    max_matching_size::Int
end

function BipartieMatchingProblem{T}(left_partition::Vector{Int}, right_partition::Vector{Int}) where {T<:Real}
    BipartieMatchingProblem{T}(
        NetworkGraph{T}(),
        left_partition,
        right_partition,
        Dict{Int, Int}(),
        0
    )
end

function add_node_to_left!(problem::BipartieMatchingProblem{T}, node_id::Int) where {T<:Real}
    if !(node_id in problem.left_partition)
        push!(problem.left_partition, node_id)
        add_node!(problem.graph, node_id)
    end
    return problem
end

function add_node_to_right!(problem::BipartieMatchingProblem{T}, node_id::Int) where {T<:Real}
    if !(node_id in problem.right_partition)
        push!(problem.right_partition, node_id)
        add_node!(problem.graph, node_id)
    end
    return problem
end

function add_edge_between_partitions!(problem::BipartieMatchingProblem{T}, from::Int, to::Int, capacity::T = one(T)) where {T<:Real}
    if !(from in problem.left_partition)
        throw(ArgumentError("Node $from is not in the left partition"))
    end
    if !(to in problem.right_partition)
        throw(ArgumentError("Node $to is not in the right partition"))
    end
    add_edge!(problem.graph, from, to, capacity)
    return problem
end

function get_max_matching_size(problem::BipartieMatchingProblem{T}) where {T<:Real}
    return problem.max_matching_size
end

function get_matching(problem::BipartieMatchingProblem{T}) where {T<:Real}
    return problem.matching
end

function compute_matching!(problem::BipartieMatchingProblem{T}) where {T<:Real}
    # Hopcroft-Karp algorithm for maximum bipartite matching
    if isempty(problem.left_partition) || isempty(problem.right_partition)
        problem.matching = Dict{Int, Int}()
        problem.max_matching_size = 0
        return problem
    end

    adj = Dict{Int, Vector{Int}}()
    for u in problem.left_partition
        neigh = [e.to for e in outgoing_edges(problem.graph, u) if e.to in problem.right_partition]
        adj[u] = neigh
    end

    pair_left = Dict(u => 0 for u in problem.left_partition)
    pair_right = Dict(v => 0 for v in problem.right_partition)
    dist = Dict{Int, Int}()

    function bfs()
        queue = Int[]
        for u in problem.left_partition
            if pair_left[u] == 0
                dist[u] = 0
                push!(queue, u)
            else
                dist[u] = typemax(Int)
            end
        end
        found = false
        while !isempty(queue)
            u = popfirst!(queue)
            for v in adj[u]
                if pair_right[v] == 0
                    found = true
                elseif dist[pair_right[v]] == typemax(Int)
                    dist[pair_right[v]] = dist[u] + 1
                    push!(queue, pair_right[v])
                end
            end
        end
        return found
    end

    function dfs(u)
        for v in adj[u]
            if pair_right[v] == 0 || (dist[pair_right[v]] == dist[u] + 1 && dfs(pair_right[v]))
                pair_left[u] = v
                pair_right[v] = u
                return true
            end
        end
        dist[u] = typemax(Int)
        return false
    end

    matching = 0
    while bfs()
        for u in problem.left_partition
            if pair_left[u] == 0
                if dfs(u)
                    matching += 1
                end
            end
        end
    end

    problem.matching = Dict{Int, Int}()
    for (u, v) in pair_left
        if v != 0
            problem.matching[u] = v
        end
    end
    problem.max_matching_size = matching
    return problem
end
