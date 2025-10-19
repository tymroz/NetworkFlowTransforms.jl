using GLPK
using Graphs
using GraphsFlows
using NetworkFlowTransforms
using Test


@testset "Pusty problem" begin
    mcf = MinCostFlowProblem{Int}(4)

    flow_cost, _ = compute_min_cost_flow!(mcf, 1, 4)
    @test flow_cost == 0
end

@testset "Konstruktor przez gotowy graf, wektor popytu, macierz przepustowosci i macierz kosztow" begin
    flow_graph = DiGraph(4)
    flow_edges = [
    (1,2,15,4),(1,3,10,2),(2,4,10,1),(3,4,10,3)
    ]

    capacity_matrix = zeros(Int, 4, 4)
    cost_matrix = zeros(Int, 4, 4)

    node_demand = [-20, 0, 0, 20]

    for e in flow_edges
        u, v, cap, cost = e
        add_edge!(flow_graph, u, v)
        capacity_matrix[u, v] = cap
        cost_matrix[u, v] = cost
    end

    mcf = MinCostFlowProblem{Int}(flow_graph, node_demand, capacity_matrix, cost_matrix)

    flow_cost, _ = compute_min_cost_flow!(mcf, 1, 4)
    @test flow_cost == 100
end


@testset "Ustawiony source i sink" begin
    flow_graph = DiGraph(4)
    flow_edges = [
    (1,2,15,4),(1,3,10,2),(2,4,10,1),(3,4,10,3)
    ]

    capacity_matrix = zeros(Int, 4, 4)
    cost_matrix = zeros(Int, 4, 4)

    node_demand = [-20, 0, 0, 20]

    for e in flow_edges
        u, v, cap, cost = e
        add_edge!(flow_graph, u, v)
        capacity_matrix[u, v] = cap
        cost_matrix[u, v] = cost
    end

    mcf = MinCostFlowProblem{Int}(flow_graph, node_demand, capacity_matrix, cost_matrix)

    set_source!(mcf, 1)
    set_sink!(mcf, 4)
    flow_cost, _ = compute_min_cost_flow!(mcf)
    @test flow_cost == 100
end


@testset "Konstruktor pustego grafu i dodawanie reczne krawedzi" begin
    flow_edges = [
    (1, 2, 15, 4), (1, 3, 10, 2), (2, 4, 10, 1), (3, 4, 10, 3)
    ]

    mcf = MinCostFlowProblem{Int}(4)

    set_node_demand!(mcf, 1, -20)
    set_node_demand!(mcf, 4, 20)

    for e in flow_edges
        u, v, cap, cost = e
        add_edge_mcf!(mcf, u, v, cap, cost)
    end

    flow_cost, _ = compute_min_cost_flow!(mcf, 1, 4)
    @test flow_cost == 100
end