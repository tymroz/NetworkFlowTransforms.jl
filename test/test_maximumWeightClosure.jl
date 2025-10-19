using NetworkFlowTransforms
using Test


@testset "pusty problem" begin
    mwc = MaximumWeightClosureProblem{Float64}( DiGraph(0) )
    
    w, n = compute_max_weight_closure!(mwc)
    @test w == 0.0
    @test n == Int[]
end


@testset "Maximum Weight Closure" begin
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
    w, n = compute_max_weight_closure!(mwc)
    
    @test n == [3, 4, 5]
    @test w == 17
end
