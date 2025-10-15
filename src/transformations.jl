function maxFlow_to_minCostFlow(maxFlow_problem::MaxFlowProblem{T}) where {T<:Real}
    graph = maxFlow_problem.graph
    source = maxFlow_problem.source
    sink = maxFlow_problem.sink

    mcf = MinCostFlowProblem{T}(source, sink)
    for e in graph.edges
        add_edge!(mcf.graph, e.from, e.to, e.capacity, zero(T))
    end

    add_edge!(mcf.graph, sink, source, typemax(T), T(-1))

    return mcf
end

function shortestPath_to_minCostFlow(sp_problem::ShortestPathProblem{T}) where {T<:Real}
    graph = sp_problem.graph
    source = sp_problem.source
    sink = sp_problem.target

    mcf = MinCostFlowProblem{T}(source, sink)
    set_demand!(mcf, source, T(1))
    set_demand!(mcf, sink, T(-1))
    for e in graph.edges
        add_edge!(mcf.graph, e.from, e.to, e.capacity, e.cost)
    end

    return mcf
end

function assignment_to_minCostFlow(assignment_problem::AssignmentProblem{T}) where {T<:Real}
    n = assignment_problem.n
    source = 1
    sink = n * 2

    mcf = MinCostFlowProblem{T}(source, sink)
    for i in 1:n
        for j in 1:n
            add_edge!(mcf.graph, i, j+n, T(1), assignment_problem.cost_matrix[i, j])
        end
    end

    for i in 1:n
        set_demand!(mcf, i, T(1))
        set_demand!(mcf, i+n, T(-1))
    end
    
    return mcf
end

function bipartieMatching_to_maxFlow(bp_problem::BipartieMatchingProblem{T}) where {T<:Real}
    graph = bp_problem.graph
    left = bp_problem.left_partition
    right = bp_problem.right_partition

    n_left = length(left)
    n_right = length(right)

    source = n_left + n_right + 1
    sink = n_left + n_right + 2

    mf = MaxFlowProblem{T}(source, sink)
    for u in left
        add_edge!(mf.graph, source, u, T(1))
    end
    for v in right
        add_edge!(mf.graph, v, sink, T(1))
    end
    for e in graph.edges
        add_edge!(mf.graph, e.from, e.to, T(1))
    end

    return mf
end

function maximumWeightClosure_to_maxFlow(mwc_problem::MaxWeightClosureProblem{T}) where {T<:Real}
    graph = mwc_problem.graph
    weights = mwc_problem.weights

    n = mwc_problem.graph.node_count

    source = n + 1
    sink = n + 2

    mf = MaxFlowProblem{T}(source, sink)

    for node in graph.nodes
        weight = get_weight(mwc_problem, node)
        if weight > 0
            add_edge!(mf.graph, source, node, weight)
        elseif weight < 0
            add_edge!(mf.graph, node, sink, -weight)
        end
    end

    for e in graph.edges
        add_edge!(mf.graph, e.from, e.to, typemax(T))
    end

    return mf
end