mutable struct MaxFlowProblem{T<:Real}
    graph::NetworkGraph{T}
    source::Int                 # source
    sink::Int                   # sink
    max_flow::T                 # max flow
end


function MaxFlowProblem{T}(source::Int, sink::Int) where {T<:Real}
    MaxFlowProblem{T}(
        NetworkGraph{T}(),
        source,
        sink,
        zero(T)
    )
end


function get_max_flow(problem::MaxFlowProblem{T}) where {T<:Real}
    return problem.max_flow
end


function compute_max_flow!(problem::MaxFlowProblem{T}) where {T<:Real}
    graph = problem.graph
    source = problem.source
    sink = problem.sink
    n = graph.node_count
    max_flow = zero(T)

    residual = [edge.capacity for edge in graph.edges]
    parent = fill(-1, n + 1)

    function bfs()
        visited = fill(false, n + 1)
        queue = [source]
        visited[source] = true
        parent .= -1

        while !isempty(queue)
            u = popfirst!(queue)
            for eid in graph.adjacency_list[u]
                edge = graph.edges[eid]
                v = edge.to
                if !visited[v] && residual[eid] > 0
                    queue = push!(queue, v)
                    parent[v] = eid
                    visited[v] = true
                    if v == sink
                        return true
                    end
                end
            end
        end
        return false
    end

    while bfs()
        path_flow = typemax(T)
        v = sink
        while v != source
            eid = parent[v]
            path_flow = min(path_flow, residual[eid])
            v = graph.edges[eid].from
        end

        v = sink
        while v != source
            eid = parent[v]
            residual[eid] -= path_flow
            graph.edges[eid].flow += path_flow
            rev_eid = findfirst(e -> graph.edges[e].from == graph.edges[eid].to && graph.edges[e].to == graph.edges[eid].from, 1:length(graph.edges))
            if rev_eid !== nothing
                residual[rev_eid] += path_flow
                graph.edges[rev_eid].flow -= path_flow
            end
            v = graph.edges[eid].from
        end

        max_flow += path_flow
    end

    problem.max_flow = max_flow
    return max_flow
end
