using NetworkFlowTransforms
using Test


@testset "Konstruktor przez gotowy graf i macierz orzepustowosci" begin
    flow_graph = DiGraph(8)
    flow_edges = [
    (1,2,10),(1,3,5),(1,4,15),(2,3,4),(2,5,9),
    (2,6,15),(3,4,4),(3,6,8),(4,7,16),(5,6,15),
    (5,8,10),(6,7,15),(6,8,10),(7,3,6),(7,8,10)
    ]

    capacity_matrix = zeros(Int, 8, 8)

    for e in flow_edges
        u, v, f = e
        add_edge!(flow_graph, u, v)
        capacity_matrix[u, v] = f
    end

    mf = MaxFlowProblem{Int}(flow_graph, capacity_matrix)

    f, _ = compute_max_flow!(mf, 1, 8)
    @test f == 28
end


@testset "Ustawione source i sink" begin
    flow_graph = DiGraph(8)
    flow_edges = [
    (1,2,10),(1,3,5),(1,4,15),(2,3,4),(2,5,9),
    (2,6,15),(3,4,4),(3,6,8),(4,7,16),(5,6,15),
    (5,8,10),(6,7,15),(6,8,10),(7,3,6),(7,8,10)
    ]

    capacity_matrix = zeros(Int, 8, 8)

    for e in flow_edges
        u, v, f = e
        add_edge!(flow_graph, u, v)
        capacity_matrix[u, v] = f
    end

    mf = MaxFlowProblem{Int}(flow_graph, capacity_matrix)

    set_source!(mf, 1)
    set_sink!(mf, 8)
    f, _ = compute_max_flow!(mf)
    @test f == 28
end


@testset "Konstruktor pustego grafu i dodawanie reczne krawedzi" begin
    flow_edges = [
    (1, 2, 4), (1, 3, 5), (2, 4, 7), (3, 4, 8)
    ]

    mf = MaxFlowProblem{Int}(4)

    for e in flow_edges
        u, v, f = e
        add_edge_mf!(mf, u, v, f)
    end

    f, _ = compute_max_flow!(mf, 1, 4)
    @test f == 9
end

@testset "Pusty problem" begin
    mf = MaxFlowProblem{Int}(4)

    f, _ = compute_max_flow!(mf, 1, 4)
    @test f == 0
end