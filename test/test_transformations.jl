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
    @test get_distance(sp) == get_min_cost(mcf)
end

@testset "Assignment to Min Cost Flow" begin
    cost_matrix = [10.0 12.0 19.0 11.0;
                   5.0 10.0 7.0 8.0;
                   12.0 14.0 13.0 11.0;
                   8.0 15.0 11.0 9.0]
    asg = AssignmentProblem{Float64}(cost_matrix)

    mcf = assignment_to_minCostFlow(asg)
    @test isa(mcf, MinCostFlowProblem{Float64})

    compute_assignment!(asg)
    @test get_total_cost(asg) == 38.0

    compute_min_cost_flow!(mcf)
    @test get_min_cost(mcf) == get_total_cost(asg)
end

@testset "Bipartie Matching to Max Flow" begin
    left = [1, 2, 3]
    right = [4, 5, 6, 7]
    bp = BipartieMatchingProblem{Float64}(left, right)

    add_edge_between_partitions!(bp, 1, 4, 1.0)
    add_edge_between_partitions!(bp, 1, 5, 1.0)
    add_edge_between_partitions!(bp, 2, 5, 1.0)
    add_edge_between_partitions!(bp, 2, 7, 1.0)
    add_edge_between_partitions!(bp, 3, 6, 1.0)

    compute_matching!(bp)

    mf = bipartieMatching_to_maxFlow(bp)
    @test isa(mf, MaxFlowProblem{Float64})

    compute_matching!(bp)
    @test get_max_matching_size(bp) == 3

    compute_max_flow!(mf)
    @test get_max_flow(mf) == get_max_matching_size(bp)
end

@testset "Maximum Weight Closure to Max Flow" begin
    mwc = MaxWeightClosureProblem{Float64}()
    add_edge!(mwc.graph, 1, 2, 0.0)
    add_edge!(mwc.graph, 1, 4, 0.0)
    add_edge!(mwc.graph, 3, 4, 0.0)
    add_edge!(mwc.graph, 2, 5, 0.0)
    add_edge!(mwc.graph, 4, 5, 0.0)
    set_weight!(mwc, 1, 8.0)
    set_weight!(mwc, 2, -9.0)
    set_weight!(mwc, 3, 7.0)
    set_weight!(mwc, 4, 0.0)
    set_weight!(mwc, 5, 10.0)

    mf = maximumWeightClosure_to_maxFlow(mwc)
    @test isa(mf, MaxFlowProblem{Float64})

    compute_max_weight_closure!(mwc)
    closure = get_max_closure(mwc)
    closure_weight = get_max_closure_weight(mwc)
    @test sort(closure) == [3, 4, 5]
    @test closure_weight == 17.0

    compute_max_flow!(mf)
    @test closure_weight == get_sum_of_all_positive_weights(mwc) - get_max_flow(mf) 

    # Test case with no positive weight nodes

    mwc2 = MaxWeightClosureProblem{Float64}()
    add_edge!(mwc2.graph, 1, 2, 0.0)
    add_edge!(mwc2.graph, 1, 4, 0.0)
    add_edge!(mwc2.graph, 3, 4, 0.0)
    add_edge!(mwc2.graph, 2, 5, 0.0)
    add_edge!(mwc2.graph, 4, 5, 0.0)
    set_weight!(mwc2, 1, 8.0)
    set_weight!(mwc2, 2, -9.0)
    set_weight!(mwc2, 3, 7.0)
    set_weight!(mwc2, 4, 0.0)
    set_weight!(mwc2, 5, -10.0)

    mf2 = maximumWeightClosure_to_maxFlow(mwc2)
    @test isa(mf2, MaxFlowProblem{Float64})

    compute_max_weight_closure!(mwc2)
    closure2 = get_max_closure(mwc2)
    closure_weight2 = get_max_closure_weight(mwc2)
    @test sort(closure2) == []
    @test closure_weight2 == 0.0

    compute_max_flow!(mf2)
    @test closure_weight2 == get_sum_of_all_positive_weights(mwc2) - get_max_flow(mf2)
end