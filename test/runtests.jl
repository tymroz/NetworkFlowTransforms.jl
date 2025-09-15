using NetworkFlowTransforms
using Test

@testset "NetworkFlowTransforms" begin
    @testset "Network graph structure" begin
        include("test_networkGraph.jl")
    end
    
    @testset "Max Flow structure" begin
        include("test_maxFlow.jl")
    end

    @testset "Min Cost Flow structure" begin
        include("test_minCostFlow.jl")
    end
end