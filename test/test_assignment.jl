using NetworkFlowTransforms
using Test

@testset "No feasible assignment" begin
    problem = AssignmentProblem{Int}(3)
    cost, asg = compute_min_cost_assignment!(problem)

    @test cost == zero(Int)
end

@testset "Kompletna macierz " begin
    cost_matrix = [10.0 12.0 19.0 11.0;
                   5.0 10.0 7.0 8.0;
                   12.0 14.0 13.0 11.0;
                   8.0 15.0 11.0 9.0]
    problem = AssignmentProblem{Float64}(cost_matrix)
    total_cost, asg = compute_min_cost_assignment!(problem)
    @test total_cost == 38.0
end

@testset "Reczne wpisywanie kosztow" begin
    problem = AssignmentProblem{Int}(3)
    set_cost!(problem, 1, 1, 77)
    set_cost!(problem, 1, 2, 51)
    set_cost!(problem, 1, 3, 42)
    set_cost!(problem, 2, 1, 72)
    set_cost!(problem, 2, 2, 4)
    set_cost!(problem, 2, 3, 47)
    set_cost!(problem, 3, 1, 24)
    set_cost!(problem, 3, 2, 50)
    set_cost!(problem, 3, 3, 77)

    total_cost, asg = compute_min_cost_assignment!(problem)
    @test total_cost == 70
    @test asg == [(1, 3), (2, 2), (3, 1)]
end
