using NetworkFlowTransforms
using Test

@testset "Maximum Weight Closure - empty problem" begin
    mwc = MaxWeightClosureProblem{Float64}()
    @test isa(mwc, MaxWeightClosureProblem{Float64})
    compute_max_weight_closure!(mwc)
    @test get_max_closure(mwc) == Int[]
    @test get_max_closure_weight(mwc) == 0.0
end

@testset "Maximum Weight Closure" begin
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
    compute_max_weight_closure!(mwc)
    closure = get_max_closure(mwc)
    closure_weight = get_max_closure_weight(mwc)
    @test sort(closure) == [3, 4, 5]
    @test closure_weight == 17.0
end