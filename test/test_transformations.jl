using NetworkFlowTransforms
using Test


@testset "Max FLow to Min Cost Flow" begin
    flow_graph = DiGraph(8)
    flow_edges = [
    (1,2,10),(1,3,5),(1,4,15),(2,3,4),(2,5,9),
    (2,6,15),(3,4,4),(3,6,8),(4,7,16),(5,6,15),
    (5,8,10),(6,7,15),(6,8,10),(7,3,6),(7,8,10)
    ]

    capacity_matrix = zeros(Int, 8, 8)

    for e in flow_edges
        u, v, f = e
        add_edge!(flow_graph, u, v)
        capacity_matrix[u, v] = f
    end

    mf = MaxFlowProblem{Int}(flow_graph, capacity_matrix)
    set_source!(mf, 1)
    set_sink!(mf, 8)
    mcf = maxFlow_to_minCostFlow(mf)
    @test isa(mcf, MinCostFlowProblem{Int})

    f, _ = compute_max_flow!(mf, 1, 8)
    @test f == 28

    mcf_f, _ = compute_min_cost_flow!(mcf, 1, 8)
    @test abs(mcf_f) == f
end


@testset "Shortest Path to Min Cost Flow" begin
    sp = ShortestPathProblem{Int}(4)

    add_edge_sp!(sp, 1, 2, 1)
    add_edge_sp!(sp, 2, 4, 5)
    add_edge_sp!(sp, 1, 3, 2)
    add_edge_sp!(sp, 3, 4, 1)

    mcf = shortestPath_to_minCostFlow(sp)
    @test isa(mcf, MinCostFlowProblem{Int})

    dist = compute_shortest_path!(sp, false, 1, 4)
    @test dist == 3

    f, _ = compute_min_cost_flow!(mcf)
    @test dist == f
end


@testset "Assignment to Min Cost Flow" begin
    cost_matrix = [77  51  42;
                   72  4  47;
                   24  50  77]
    asg = AssignmentProblem{Int}(cost_matrix)

    mcf = assignment_to_minCostFlow(asg)
    @test isa(mcf, MinCostFlowProblem{Int})

    total_cost, asg_sol = compute_min_cost_assignment!(asg)
    @test total_cost == 70
    @test asg_sol == [(1, 3), (2, 2), (3, 1)]

    flow_cost, flow_matrix = compute_min_cost_flow!(mcf)
    @test flow_cost == total_cost
    @test flow_matrix[1, 6] == 1
    @test flow_matrix[2, 5] == 1
    @test flow_matrix[3, 4] == 1
    @test flow_matrix == sparse([3, 2, 1], [4, 5, 6], [1.0, 1.0, 1.0], 6, 6)
end


@testset "Bipartie Cardinality Matching Problem to Max FLow" begin
    bp = BipartiteCardinalityMatchingProblem{Int}(DiGraph(7))
    add_edge_between_partitions!(bp, 1, 4)
    add_edge_between_partitions!(bp, 2, 5)
    add_edge_between_partitions!(bp, 1, 5)
    add_edge_between_partitions!(bp, 2, 7)
    add_edge_between_partitions!(bp, 3, 6)

    mf = bipartiteMatching_to_maxFlow(bp)
    @test isa(mf, MaxFlowProblem{Int})

    weight, matching = compute_matching!(bp)
    @test weight == 3
    @test matching == [4, 5, 6]

    flow, flow_matrix = compute_max_flow!(mf)
    @test flow == weight
    @test flow_matrix[1, 4] == 1
    @test flow_matrix[2, 5] == 1
    @test flow_matrix[3, 6] == 1
end


@testset "Maximum Weight Closure to Max Flow" begin
    mwc = MaximumWeightClosureProblem{Int}( DiGraph(5) )
    add_edge_mwc!(mwc, 1, 2)
    add_edge_mwc!(mwc, 1, 4)
    add_edge_mwc!(mwc, 3, 4)
    add_edge_mwc!(mwc, 2, 5)
    add_edge_mwc!(mwc, 4, 5)
    set_weight!(mwc, 1, 8)
    set_weight!(mwc, 2, -9)
    set_weight!(mwc, 3, 7)
    set_weight!(mwc, 4, 0)
    set_weight!(mwc, 5, 10)

    mf = maximumWeightClosure_to_maxFlow(mwc)
    @test isa(mf, MaxFlowProblem{Int})
    
    w, n = compute_max_weight_closure!(mwc)
    @test n == [3, 4, 5]
    @test w == 17

    flow, _ = compute_max_flow!(mf)
    @test w == get_sum_of_all_positive_weights(mwc) - flow


    mwc2 = MaximumWeightClosureProblem{Float64}( DiGraph(5) )
    add_edge_mwc!(mwc2, 1, 2)
    add_edge_mwc!(mwc2, 1, 4)
    add_edge_mwc!(mwc2, 3, 4)
    add_edge_mwc!(mwc2, 2, 5)
    add_edge_mwc!(mwc2, 4, 5)
    set_weight!(mwc2, 1, 8.0)
    set_weight!(mwc2, 2, -9.0)
    set_weight!(mwc2, 3, 7.0)
    set_weight!(mwc2, 4, 0.0)
    set_weight!(mwc2, 5, -10.0)

    mf2 = maximumWeightClosure_to_maxFlow(mwc2)
    @test isa(mf2, MaxFlowProblem{Float64})
    
    w2, n2 = compute_max_weight_closure!(mwc2)
    @test n2 == []
    @test w2 == 0.0

    flow2, _ = compute_max_flow!(mf2)
    @test w2 == get_sum_of_all_positive_weights(mwc2) - flow2
end


@testset "Shortest Path to Assignment" begin
    sp = ShortestPathProblem{Int}(4)

    add_edge_sp!(sp, 1, 2, 1)
    add_edge_sp!(sp, 2, 4, 5)
    add_edge_sp!(sp, 1, 3, 2)
    add_edge_sp!(sp, 3, 4, 1)

    asg = shortestPath_to_assignment(sp)
    @test isa(asg, AssignmentProblem{Int})

    di = compute_shortest_path!(sp, false)
    @test di == 3

    res, pairs = compute_min_cost_assignment!(asg)
    @test res == di

    sp2 = ShortestPathProblem{Int}(4)

    add_edge_sp!(sp2, 1, 2, 1)
    add_edge_sp!(sp2, 2, 4, 5)
    add_edge_sp!(sp2, 1, 3, 2)
    add_edge_sp!(sp2, 3, 4, 1)
    set_source!(sp2, 2)
    set_target!(sp2, 4)

    asg2 = shortestPath_to_assignment(sp2)
    @test isa(asg2, AssignmentProblem{Int})

    di2 = compute_shortest_path!(sp2, false)
    @test di2 == 5

    res2, pairs2 = compute_min_cost_assignment!(asg2)
    @test res2 == di2


    sp3 = ShortestPathProblem{Int}(4)

    add_edge_sp!(sp3, 1, 2, 1)
    add_edge_sp!(sp3, 2, 4, 5)
    add_edge_sp!(sp3, 1, 3, 2)
    add_edge_sp!(sp3, 3, 4, 1)
    set_source!(sp3, 1)
    set_target!(sp3, 3)

    asg3 = shortestPath_to_assignment(sp3)
    @test isa(asg3, AssignmentProblem{Int})

    di3 = compute_shortest_path!(sp3, false)
    @test di3 == 2

    res3, pairs3 = compute_min_cost_assignment!(asg3)
    @test res3 == di3


    sp4 = ShortestPathProblem{Int}(5)

    add_edge_sp!(sp4, 1, 2, 1)
    add_edge_sp!(sp4, 2, 4, 5)
    add_edge_sp!(sp4, 1, 3, 2)
    add_edge_sp!(sp4, 3, 4, 1)
    add_edge_sp!(sp4, 2, 5, 8)
    set_source!(sp4, 2)
    set_target!(sp4, 4)

    asg4 = shortestPath_to_assignment(sp4)
    @test isa(asg4, AssignmentProblem{Int})

    di4 = compute_shortest_path!(sp4, false)
    @test di4 == 5

    res4, pairs4 = compute_min_cost_assignment!(asg4)
    @test res4 == di4
end


@testset "Knapsack to Shortest Path" begin
    n = 3
    cap = 5
    utils = [3, 4, 5]
    weis = [2, 3, 4]
    knp = KnapsackProblem{Int}(n, cap)
    set_utilities!(knp, utils)
    set_weights!(knp, weis)

    optimal, selected = compute_knapsack!(knp)
    @test optimal == 7
    @test selected == [1,2]

    sp = knapsack_to_shortestPath(knp)
    @test isa(sp, ShortestPathProblem{Int})

    dist = compute_shortest_path!(sp, true)
    @test abs(dist) == optimal
    
    
    utils2 = [40, 15, 20, 10]
    weis2 = [4, 2, 3, 1]
    knp2 = KnapsackProblem{Int}(4, 6)
    set_utilities!(knp2, utils2)
    set_weights!(knp2, weis2)

    optimal2, selected2 = compute_knapsack!(knp2)
    @test optimal2 == 55

    sp2 = knapsack_to_shortestPath(knp2)
    @test isa(sp2, ShortestPathProblem{Int})    

    dist2 = compute_shortest_path!(sp2, true)
    @test abs(dist2) == optimal2
end


@testset "Convex Cost Flow to Min Cost Flow" begin
    problem2 = ConvexCostFlowProblem{Float64}(2)
    add_edge_ccf!(problem2, 1, 2, 10.0, x -> 2*x^2 + 3*x)
    set_source!(problem2, 1)
    set_sink!(problem2, 2)
    set_node_demand!(problem2, 1, -3.0)
    set_node_demand!(problem2, 2, 3.0)
    cost2, flow2 = compute_convex_cost_flow!(problem2)
    @test cost2 == 27

    mcf2 = convexCostFlow_to_minCostFlow(problem2)
    @test isa(mcf2, MinCostFlowProblem{Float64})
    mcf_cost2, mcf_flow2 = compute_min_cost_flow!(mcf2)
    @test mcf_cost2 == cost2


    problem = ConvexCostFlowProblem{Float64}(2)
    add_edge_ccf!(problem, 1, 2, 10.0, x -> x^2)
    set_source!(problem, 1)
    set_sink!(problem, 2)
    set_node_demand!(problem, 1, -5.0)
    set_node_demand!(problem, 2, 5.0)
    cost, flow = compute_convex_cost_flow!(problem)
    @test cost == 25

    mcf = convexCostFlow_to_minCostFlow(problem)
    @test isa(mcf, MinCostFlowProblem{Float64})
    mcf_cost, mcf_flow = compute_min_cost_flow!(mcf)
    @test mcf_cost == cost
end


@testset "Dynamic Lot Sizing to Min Cost Flow" begin
    p = DynamicLotSizingProblem{Float64}(3)
	set_demands!(p, [5.0, 0.0, 5.0])
	set_production_costs!(p, [1.0, 3.0, 2.0])
	set_inventory_costs!(p, [0.1, 0.1])
    cost, prod, inv = compute_dynamic_lot_sizing!(p)
	@test cost == 11.0

    mcf = dynamicLotSizing_to_minCostFlow(p)
    @test isa(mcf, MinCostFlowProblem{Float64})

    mcf_cost, mcf_flow = compute_min_cost_flow!(mcf)
    @test mcf_cost == cost
end