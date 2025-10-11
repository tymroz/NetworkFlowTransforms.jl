using JuMP
using GLPK

mutable struct AssignmentProblem{T<:Real}
    cost_matrix::Array{T, 2}
    n::Int                          # number of vertices in each partition
    total_cost::T
    assignments::Dict{Int, Int}     # assigned pairs
end

function AssignmentProblem{T}(cost_matrix::Array{T, 2}) where {T<:Real}
    n, m = size(cost_matrix)
    if n != m
        error("Cost matrix must be square")
    end
    AssignmentProblem{T}(cost_matrix, n, zero(T), Dict{Int, Int}())
end

function AssignmentProblem{T}(n::Int) where {T<:Real}
    cost_matrix = fill(typemax(T), n, n)
    AssignmentProblem{T}(cost_matrix, n, zero(T), Dict{Int, Int}())
end

function get_total_cost(problem::AssignmentProblem{T}) where {T<:Real}
    return problem.total_cost
end

function get_assignments(problem::AssignmentProblem{T}) where {T<:Real}
    return problem.assignments
end

function set_cost!(problem::AssignmentProblem{T}, n1::Int, n2::Int, cost::T) where {T<:Real}
    problem.cost_matrix[n1, n2] = cost
end

function compute_assignment!(problem::AssignmentProblem{T}) where {T<:Real}
    model = Model(GLPK.Optimizer)
    n = problem.n
    @variable(model, x[1:n, 1:n], Bin)
    @objective(model, Min, sum(problem.cost_matrix[i, j] * x[i, j] for i in 1:n, j in 1:n))
    @constraint(model, [i=1:n], sum(x[i, j] for j in 1:n) == 1)
    @constraint(model, [j=1:n], sum(x[i, j] for i in 1:n) == 1)

    optimize!(model)

    assignments = Dict{Int, Int}()
    total_cost = 0.0

    if termination_status(model) == MOI.OPTIMAL
        for i in 1:n
            for j in 1:n
                if value(x[i, j]) > 0.5
                    assignments[i] = j
                    total_cost += problem.cost_matrix[i, j]
                end
            end
        end
    else
        error("No optimal assignment found")
    end

    problem.assignments = assignments
    problem.total_cost = total_cost
end