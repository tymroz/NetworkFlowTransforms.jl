using NetworkFlowTransforms
using SparseArrays
using Test

@testset "Pusty problem" begin
    sp = ShortestPathProblem{Int}(4)

    dist = compute_shortest_path!(sp, false, 1, 4)
    @test dist == typemax(Int)
end

@testset "Konstruktor przez gotowy graf i macierz wag" begin
    sp_graph = DiGraph(4)
    sp_edges = [
    (1,2,1),(1,3,4),(2,4,2),(3,4,1)
    ]

    weights_matrix = spzeros(Int, 4, 4)

    for e in sp_edges
        u, v, w = e
        add_edge!(sp_graph, u, v)
        weights_matrix[u, v] = w
    end

    sp = ShortestPathProblem{Int}(sp_graph, weights_matrix, 1, 4)

    dist = compute_shortest_path!(sp, false)
    @test dist == 3
end

@testset "Ustawiony source i target" begin
    sp_edges = [
    (1,2,1),(1,3,4),(2,4,2),(3,4,1)
    ]

    sp = ShortestPathProblem{Int}(4)

    for e in sp_edges
        u, v, w = e
        add_edge_sp!(sp, u, v, w)
    end

    set_source!(sp, 1)
    set_target!(sp, 4)
    dist = compute_shortest_path!(sp, false)
    @test dist == 3
end

@testset "Konstruktor pustego grafu i dodawanie reczne krawedzi" begin
    sp_edges = [
    (1,2,1),(1,3,4),(2,4,2),(3,4,1)
    ]

    sp = ShortestPathProblem{Int}(4)

    for e in sp_edges
        u, v, w = e
        add_edge_sp!(sp, u, v, w)
    end

    dist = compute_shortest_path!(sp, false, 1, 4)
    @test dist == 3
end