using Graphs
using GraphsFlows
using NetworkFlowTransforms
using Test

@testset "NetworkFlowTransforms" begin
    
    @testset "Max Flow structure" begin
        include("test_maxFlow.jl")
    end

    @testset "Min Cost Flow structure" begin
        include("test_minCostFlow.jl")
    end

    @testset "Shortest Path" begin
        include("test_shortestPath.jl")
    end

    @testset "Assignment Problem" begin
        include("test_assignment.jl")
    end

    @testset "Bipartie Matching" begin
        include("test_bipartiteMatching.jl")
    end

    @testset "Maximum Weight Closure" begin
        include("test_maximumWeightClosure.jl")
    end

    @testset "Knapsack" begin
        include("test_knapsack.jl")
    end

    @testset "Convex Cost Flow" begin
        include("test_convexCostFlow.jl")
    end

    @testset "Dynamic Lot Sizing" begin
        include("test_dynamicLotSizing.jl")
    end

    @testset "Nonzero Lower Bounds MCF" begin
        include("test_nonZeroLowerBoundsMCF.jl")
    end

    @testset "Transformations" begin
        include("test_transformations.jl")
    end
end