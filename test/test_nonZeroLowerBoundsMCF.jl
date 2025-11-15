using NetworkFlowTransforms
using Test


@testset "Nonzero Lower Bounds MCF" begin
    @testset "Prosty problem z dolnymi ograniczeniami" begin
        p = NonzeroLowerBoundsMCFProblem{Int}(4)
        add_edge_nzlb!(p, 1, 2, 4, 10, 3)
        add_edge_nzlb!(p, 1, 3, 1, 15, 2)
        add_edge_nzlb!(p, 2, 4, 4, 20, 1)
        add_edge_nzlb!(p, 3, 4, 1, 10, 4)

        set_node_demand!(p, 1, -5)
        set_node_demand!(p, 4, 5)

        cost, flow = compute_nonzero_lower_bounds_mcf!(p, 1, 4)

        @test cost == 22
        @test flow[1,2] == 4
        @test flow[1,2] >= get_edge_lower_bound_matrix(p)[1,2]
        @test flow[1,2] <= get_edge_capacity_matrix(p)[1,2]
    end
end
