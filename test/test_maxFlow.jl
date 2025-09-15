using NetworkFlowTransforms
using Test

@testset "Max FLow empty structure" begin
    mf = MaxFlowProblem{Float64}(1, 2)

    @test mf.source == 1
    @test mf.sink == 2
    @test isa(mf.graph, NetworkGraph{Float64})
    @test isempty(mf.graph.nodes)
    @test isempty(mf.graph.edges)
    @test mf.graph.node_count == 0
    @test mf.graph.edge_count == 0
    @test mf.max_flow == 0.0
end

@testset "Max Flow with correctly defined edges" begin
    mf = MaxFlowProblem{Float64}(1, 3)
    add_node!(mf.graph, 1)
    add_node!(mf.graph, 2)
    add_node!(mf.graph, 3)
    add_edge!(mf.graph, 1, 2, 5.0, 0.0, 7.0)
    add_edge!(mf.graph, 2, 3, 3.0, 0.0, 9.0)
    add_edge!(mf.graph, 1, 3, 2.0, 0.0, 13.0)

    @test mf.source == 1
    @test mf.sink == 3
    @test mf.graph.node_count == 3
    @test mf.graph.edge_count == 3
    @test 1 in mf.graph.nodes
    @test 2 in mf.graph.nodes
    @test 3 in mf.graph.nodes
    @test any(e -> e.from == 1 && e.to == 2 && e.capacity == 5.0 && e.flow == 7.0, mf.graph.edges)
    @test any(e -> e.from == 2 && e.to == 3 && e.capacity == 3.0 && e.flow == 9.0, mf.graph.edges)
    @test any(e -> e.from == 1 && e.to == 3 && e.capacity == 2.0 && e.flow == 13.0, mf.graph.edges)
end

@testset "Compute max flow" begin
    mf = MaxFlowProblem{Float64}(1, 3)

    add_node!(mf.graph, 1)
    add_node!(mf.graph, 2)
    add_node!(mf.graph, 3)
    add_edge!(mf.graph, 1, 2, 5.0, 0.0, 0.0)
    add_edge!(mf.graph, 2, 3, 3.0, 0.0, 0.0)
    add_edge!(mf.graph, 1, 3, 2.0, 0.0, 0.0)

    flow = compute_max_flow!(mf)
    @test flow ≈ 5.0
    @test mf.max_flow ≈ 5.0
end