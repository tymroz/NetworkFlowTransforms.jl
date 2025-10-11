using NetworkFlowTransforms
using Test

function create_simple_problem()
    cost_matrix = [10.0 12.0 19.0 11.0;
                   5.0 10.0 7.0 8.0;
                   12.0 14.0 13.0 11.0;
                   8.0 15.0 11.0 9.0]
    return AssignmentProblem{Float64}(cost_matrix)
end

@testset "AssignmentProblem Construction" begin
    cost_matrix = [1.0 2.0; 3.0 4.0]
    prob = AssignmentProblem{Float64}(cost_matrix)
    @test prob.n == 2
    @test prob.cost_matrix == cost_matrix
    @test prob.total_cost == 0.0
end

@testset "AssignmentProblem set_cost!" begin
    prob = AssignmentProblem{Float64}(2)
    set_cost!(prob, 1, 2, 5.0)
    @test prob.cost_matrix[1, 2] == 5.0
end

@testset "AssignmentProblem compute_assignment!" begin
    prob = create_simple_problem()
    compute_assignment!(prob)
    assignments = get_assignments(prob)
    total_cost = get_total_cost(prob)
    @test assignments[1] == 2
    @test assignments[2] == 3
    @test assignments[3] == 4
    @test assignments[4] == 1
    @test total_cost == 38.0
end
