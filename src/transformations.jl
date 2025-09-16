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