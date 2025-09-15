using Test
using NetworkFlowTransforms

@testset "NetworkGraph basic operations" begin
    # Create an empty graph
    g = NetworkGraph{Float64}()

    # Test add_node!
    add_node!(g, 1)
    add_node!(g, 2)
    @test 1 in g.nodes
    @test 2 in g.nodes
    @test g.node_count == 2

    # Test add_edge!
    eid = add_edge!(g, 1, 2, 10.0, 5.0, 7.0)
    @test eid == 1
    @test length(g.edges) == 1
    @test g.edges[1].from == 1
    @test g.edges[1].to == 2
    @test g.edges[1].capacity == 10.0
    @test g.edges[1].cost == 5.0
    @test g.edges[1].flow == 7.0
    @test g.edge_count == 1
    @test g.adjacency_list[1] == [1]
    @test g.reverse_adjacency[2] == [1]

    # Test outgoing_edges
    out_edges = outgoing_edges(g, 1)
    @test length(out_edges) == 1
    @test out_edges[1].to == 2

    # Test incoming_edges
    in_edges = incoming_edges(g, 2)
    @test length(in_edges) == 1
    @test in_edges[1].from == 1

    # Test remove_edge!
    remove_edge!(g, 1)
    @test g.adjacency_list[1] == []
    @test g.reverse_adjacency[2] == []
end