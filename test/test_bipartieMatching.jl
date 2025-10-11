using NetworkFlowTransforms
using Test

@testset "BipartieMatching basic" begin
	left = [1, 2]
	right = [3, 4]
	bp = BipartieMatchingProblem{Float64}(left, right)

	@test isa(bp.graph, NetworkGraph{Float64})
	@test bp.left_partition == left
	@test bp.right_partition == right
	@test isa(bp.matching, Dict{Int, Int})
	@test bp.max_matching_size == 0
end

@testset "Add nodes to partitions" begin
	bp = BipartieMatchingProblem{Float64}(Int[], Int[])
	add_node_to_left!(bp, 10)
	add_node_to_right!(bp, 20)

	@test 10 in bp.left_partition
	@test 20 in bp.right_partition
	@test 10 in bp.graph.nodes
	@test 20 in bp.graph.nodes
end

@testset "Add edge between partitions" begin
	left = [1]
	right = [2]
	bp = BipartieMatchingProblem{Float64}(left, right)

	add_edge_between_partitions!(bp, 1, 2, 1.0)
	@test any(e -> e.from == 1 && e.to == 2, bp.graph.edges)

	bp2 = BipartieMatchingProblem{Float64}([5], [6])
	add_node_to_left!(bp2, 7)
	@test_throws ArgumentError add_edge_between_partitions!(bp2, 8, 6, 1.0)

	@test_throws ArgumentError add_edge_between_partitions!(bp2, 7, 9, 1.0)
end

@testset "Compute matching on empty partitions" begin
    bp = BipartieMatchingProblem{Float64}(Int[], Int[])
    compute_matching!(bp)
    @test get_max_matching_size(bp) == 0
    @test get_matching(bp) == Dict{Int, Int}()
end

@testset "Compute matching simple case" begin
    left = [1, 2]
    right = [3, 4]
    bp = BipartieMatchingProblem{Float64}(left, right)

    add_edge_between_partitions!(bp, 1, 3, 1.0)
    add_edge_between_partitions!(bp, 2, 4, 1.0)

    compute_matching!(bp)

    matchings = get_matching(bp)

    @test get_max_matching_size(bp) == 2
    @test matchings[1] == 3
    @test matchings[2] == 4
end

@testset "Compute matching complex case" begin
    left = [1, 2, 3]
    right = [4, 5, 6, 7]
    bp = BipartieMatchingProblem{Float64}(left, right)

    add_edge_between_partitions!(bp, 1, 4, 1.0)
    add_edge_between_partitions!(bp, 1, 5, 1.0)
    add_edge_between_partitions!(bp, 2, 5, 1.0)
    add_edge_between_partitions!(bp, 2, 7, 1.0)
    add_edge_between_partitions!(bp, 3, 6, 1.0)

    compute_matching!(bp)

    matchings = get_matching(bp)

    @test get_max_matching_size(bp) == 3
    @test matchings[1] in [4, 5]
    @test matchings[2] in [5, 7]
    @test matchings[3] == 6
    @test matchings[1] != matchings[2]
end
