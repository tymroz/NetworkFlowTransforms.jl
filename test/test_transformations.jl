using NetworkFlowTransforms
using Test

@testset "Max FLow to Min Cost Flow" begin
    mf = MaxFlowProblem{Float64}(1, 3)

    add_node!(mf.graph, 1)
    add_node!(mf.graph, 2)
    add_node!(mf.graph, 3)
    add_edge!(mf.graph, 1, 2, 5.0, 0.0, 0.0)
    add_edge!(mf.graph, 2, 3, 3.0, 0.0, 0.0)
    add_edge!(mf.graph, 1, 3, 2.0, 0.0, 0.0)

    mcf = maxFlow_to_minCostFlow(mf)
    @test isa(mcf, MinCostFlowProblem{Float64})

    compute_max_flow!(mf)
    @test get_max_flow(mf) == 5.0

    compute_min_cost_flow!(mcf)
    @test get_max_flow(mf) == abs(get_min_cost(mcf))
end

@testset "Shortest Path to Min Cost Flow" begin
    sp = ShortestPathProblem{Float64}(1, 4)

    add_edge!(sp.graph, 1, 2, 1.0, 1.0)
    add_edge!(sp.graph, 2, 4, 1.0, 5.0)
    add_edge!(sp.graph, 1, 3, 1.0, 2.0)
    add_edge!(sp.graph, 3, 4, 1.0, 1.0)

    mcf = shortestPath_to_minCostFlow(sp)
    @test isa(mcf, MinCostFlowProblem{Float64})

    compute_shortest_path!(sp)
    @test get_distance(sp) == 3.0

    compute_min_cost_flow!(mcf)
    @test  get_distance(sp) == get_min_cost(mcf)
end