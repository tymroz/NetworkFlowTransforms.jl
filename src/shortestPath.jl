mutable struct ShortestPathProblem{T<:Real}
    graph::NetworkGraph{T}
    source::Int
    target::Int
    distance::Vector{T}
    previous::Vector{Int}
end

function ShortestPathProblem{T}(source::Int, target::Int) where {T<:Real}
    ShortestPathProblem{T}(
        NetworkGraph{T}(),
        source,
        target,
        T[],
        Int[]
    )
end

function get_distance(problem::ShortestPathProblem{T}) where {T<:Real}
    return problem.distance[problem.target]
end

function compute_shortest_path!(problem::ShortestPathProblem{T}) where {T<:Real}
    graph = problem.graph
    source = problem.source
    target = problem.target
    n = graph.node_count

    dist = fill(typemax(T), n + 1)
    prev = fill(-1, n + 1)
    visited = fill(false, n + 1)

    dist[source] = zero(T)
    queue = [(dist[source], source)]

    while !isempty(queue)
        sort!(queue)
        (_, u) = popfirst!(queue)
        if visited[u]
            continue
        end
        visited[u] = true

        for eid in graph.adjacency_list[u]
            edge = graph.edges[eid]
            v = edge.to
            cost = edge.cost
            if dist[v] > dist[u] + cost
                dist[v] = dist[u] + cost
                prev[v] = u
                push!(queue, (dist[v], v))
            end
        end
    end

    problem.distance = dist
    problem.previous = prev
    return dist[target]
end