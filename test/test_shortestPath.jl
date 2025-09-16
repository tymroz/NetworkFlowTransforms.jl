using NetworkFlowTransforms
using Test

@testset "Shortest Path Tests" begin
    problem1 = ShortestPathProblem{Float64}(1, 3)
    add_edge!(problem1.graph, 1, 2, 1.0, 2.0)
    add_edge!(problem1.graph, 2, 3, 1.0, 3.0)
    compute_shortest_path!(problem1)
    @test get_distance(problem1) == 5.0

    problem2 = ShortestPathProblem{Float64}(1, 4)
    add_edge!(problem2.graph, 1, 2, 1.0, 1.0)
    add_edge!(problem2.graph, 2, 4, 1.0, 5.0)
    add_edge!(problem2.graph, 1, 3, 1.0, 2.0)
    add_edge!(problem2.graph, 3, 4, 1.0, 1.0)
    compute_shortest_path!(problem2)
    @test get_distance(problem2) == 3.0
end