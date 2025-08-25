using NetworkFlowTransforms
using Test

@testset "NetworkFlowTransforms" begin
    @testset "Max Flow structure" begin
        include("test_maxFlow.jl")
    end

    @testset "Network graph structure" begin
        include("test_networkGraph.jl")
    end
end