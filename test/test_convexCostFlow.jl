using NetworkFlowTransforms
using Test

@testset "Test 1: Empty problem - no flow" begin
    problem = ConvexCostFlowProblem{Float64}(2)
    
    set_source!(problem, 1)
    set_sink!(problem, 2)
    set_node_demand!(problem, 1, 0.0)
    set_node_demand!(problem, 2, 0.0)
    
    cost, flow = compute_convex_cost_flow!(problem)
    
    @test cost == 0.0
    @test all(flow .== 0.0)
end


@testset "Test 2: Simple problem with a quadratic cost function" begin
    problem = ConvexCostFlowProblem{Float64}(2)
    
    add_edge_ccf!(problem, 1, 2, 10.0, x -> x^2)
    
    set_source!(problem, 1)
    set_sink!(problem, 2)
    
    set_node_demand!(problem, 1, -5.0)
    set_node_demand!(problem, 2, 5.0)
    
    cost, flow = compute_convex_cost_flow!(problem)
    
    @test flow[1, 2] == 5
    @test cost == 25
    @test flow[2, 1] == 0
end


@testset "Test 3: Problem with two paths - choosing the optimal one" begin
    problem = ConvexCostFlowProblem{Float64}(3)
    
    add_edge_ccf!(problem, 1, 2, 10.0, x -> x^2)
    add_edge_ccf!(problem, 2, 3, 10.0, x -> x^2)
    
    add_edge_ccf!(problem, 1, 3, 10.0, x -> 4*x^2)
    
    set_source!(problem, 1)
    set_sink!(problem, 3)
    
    set_node_demand!(problem, 1, -2.0)
    set_node_demand!(problem, 3, 2.0)

    cost, flow = compute_convex_cost_flow!(problem)
    
    @test cost == 8
    @test flow[1, 2] == 2 
    @test flow[2, 3] == 2 
    @test flow[1, 3] == 0 
end


@testset "Test 4: Problem with a linear-quadratic cost function" begin
    problem = ConvexCostFlowProblem{Float64}(2)
    
    add_edge_ccf!(problem, 1, 2, 10.0, x -> 2*x^2 + 3*x)
    
    set_source!(problem, 1)
    set_sink!(problem, 2)
    set_node_demand!(problem, 1, -3.0)
    set_node_demand!(problem, 2, 3.0)
    
    cost, flow = compute_convex_cost_flow!(problem)
    
    @test flow[1, 2] == 3 
    @test cost == 27 
end