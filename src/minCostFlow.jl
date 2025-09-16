using JuMP
using GLPK

mutable struct MinCostFlowProblem{T<:Real}
    graph::NetworkGraph{T}
    source::Int                 # source
    sink::Int                   # sink
    demand::Dict{Int, T}        # demand
    min_cost::T                 # min cost
end

function MinCostFlowProblem{T}(source::Int, sink::Int) where {T<:Real}
    MinCostFlowProblem{T}(
        NetworkGraph{T}(),
        source,
        sink,
        Dict{Int, T}(),
        zero(T)
    )
end

function get_min_cost(problem::MinCostFlowProblem{T}) where {T<:Real}
    return problem.min_cost
end

function set_demand!(problem::MinCostFlowProblem{T}, node::Int, demand::T) where {T<:Real}
    add_node!(problem.graph, node)
    problem.demand[node] = demand
    return problem
end

function get_demand(problem::MinCostFlowProblem{T}, node::Int) where {T<:Real}
    return get(problem.demand, node, zero(T))
end

function compute_min_cost_flow!(problem::MinCostFlowProblem{T}) where {T<:Real}
    graph = problem.graph
    source = problem.source
    sink = problem.sink
    demand = problem.demand

    model = Model(GLPK.Optimizer)
    set_silent(model)

    @variable(model, 0 <= flow[i=1:graph.edge_count] <= [e.capacity for e in graph.edges][i])

    @objective(model, Min, sum(graph.edges[i].cost * flow[i] for i in 1:graph.edge_count))

    for node in graph.nodes
        in_edges = [e.id for e in incoming_edges(graph, node)]
        out_edges = [e.id for e in outgoing_edges(graph, node)]
        node_demand = get_demand(problem, node)
        
        @constraint(model, 
            sum(flow[i] for i in out_edges) - sum(flow[i] for i in in_edges) == node_demand
        )
    end

    optimize!(model)

    if termination_status(model) == MOI.OPTIMAL
        for i in 1:graph.edge_count
            graph.edges[i].flow = value(flow[i])
        end
        problem.min_cost = objective_value(model)
    else
        error("Nie znaleziono optymalnego rozwiązania dla min cost flow.")
    end
end