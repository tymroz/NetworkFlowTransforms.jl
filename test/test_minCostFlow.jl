using Test
using NetworkFlowTransforms
using GLPK

@testset "MinCostFlow Tests" begin
    problem = MinCostFlowProblem{Float64}(1, 3)
    g = problem.graph
    add_edge!(g, 1, 2, 10.0, 2.0)
    add_edge!(g, 2, 3, 10.0, 3.0)
    set_demand!(problem, 1, 5.0)
    set_demand!(problem, 3, -5.0)
    @test get_demand(problem, 1) == 5.0
    @test get_demand(problem, 3) == -5.0
    @test get_demand(problem, 2) == 0.0
    compute_min_cost_flow!(problem)
    @test isapprox(get_min_cost(problem), 25.0; atol=1e-6)
    @test isapprox(g.edges[1].flow, 5.0; atol=1e-6)
    @test isapprox(g.edges[2].flow, 5.0; atol=1e-6)

    problem2 = MinCostFlowProblem{Float64}(1, 4)
    g2 = problem2.graph
    add_edge!(g2, 1, 2, 4.0, 1.0)
    add_edge!(g2, 2, 4, 4.0, 1.0)
    add_edge!(g2, 1, 3, 4.0, 10.0)
    add_edge!(g2, 3, 4, 4.0, 10.0)
    set_demand!(problem2, 1, 4.0)
    set_demand!(problem2, 4, -4.0)
    @test get_demand(problem2, 1) == 4.0
    @test get_demand(problem2, 4) == -4.0
    @test get_demand(problem2, 2) == 0.0
    compute_min_cost_flow!(problem2)
    @test isapprox(get_min_cost(problem2), 8.0; atol=1e-6)
    @test isapprox(g2.edges[1].flow, 4.0; atol=1e-6)
    @test isapprox(g2.edges[2].flow, 4.0; atol=1e-6)
    @test isapprox(g2.edges[3].flow, 0.0; atol=1e-6)
    @test isapprox(g2.edges[4].flow, 0.0; atol=1e-6)
end