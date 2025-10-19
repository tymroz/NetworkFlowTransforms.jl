using NetworkFlowTransforms
using Test

@testset "Pusty problem" begin
    bp = BipartiteCardinalityMatchingProblem{Float64}( DiGraph(0) )
    
    mat, pat = compute_matching!(bp)
    @test mat == 0
    @test pat == Int[]
end

@testset "gotowy graf" begin
    g = DiGraph(4)
    add_edge!(g, 1, 3)
    add_edge!(g, 2, 4)
    bp = BipartiteCardinalityMatchingProblem{Float64}(g)

    mat, pat = compute_matching!(bp)
    @test mat == 2
    @test pat == [3, 4]
end

@testset "pusty graf i dodawanie krawedzi" begin
    g = DiGraph(7)
    
    bp = BipartiteCardinalityMatchingProblem{Float64}(g)
    add_edge_between_partitions!(bp, 1, 4)
    add_edge_between_partitions!(bp, 2, 5)
    add_edge_between_partitions!(bp, 1, 5)
    add_edge_between_partitions!(bp, 2, 7)
    add_edge_between_partitions!(bp, 3, 6)

    mat, pat = compute_matching!(bp)
    @test mat == 3
    @test pat[1] in [4, 5]
    @test pat[2] in [5, 7]
    @test pat[3] == 6
    @test pat[1] != pat[2]
end
