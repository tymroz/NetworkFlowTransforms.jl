using Assignment
using SparseArrays


"""
    AssignmentProblem{T<:Real}

Structure representing the assignment problem.

# Fields
- `cost_matrix::SparseMatrixCSC{T,Int}` - square cost matrix
- `nr_of_elements_in_each_partition::Int` - number of elements in each partition (matrix size)

# Example
```julia
problem = AssignmentProblem{Float64}(3)
set_cost!(problem, 1, 2, 5.0)
set_cost!(problem, 2, 3, 3.0)
cost, assignments = compute_min_cost_assignment!(problem)
```
"""
mutable struct AssignmentProblem{T<:Real}
    cost_matrix::SparseMatrixCSC{T,Int}
    nr_of_elements_in_each_partition::Int

    function AssignmentProblem{T}(cost_matrix::SparseMatrixCSC{T,Int}) where {T<:Real}
        if size(cost_matrix, 1) != size(cost_matrix, 2)
            error("Cost matrix must be square.")
        end
        new(cost_matrix, size(cost_matrix, 1))
    end

    function AssignmentProblem{T}(cost_matrix::AbstractMatrix{T}) where {T<:Real}
        if size(cost_matrix, 1) != size(cost_matrix, 2)
            error("Cost matrix must be square.")
        end
        new(sparse(cost_matrix), size(cost_matrix, 1))
    end
end


"""
    AssignmentProblem{T}(n::Int) where {T<:Real}

Construct an empty assignment problem with the given number of elements in each partition.

# Arguments
- `n::Int` - number of elements in each partition (size of the cost matrix)

# Returns
- `AssignmentProblem{T}` - a new problem with a zeroed cost matrix
"""
function AssignmentProblem{T}(n::Int) where {T<:Real}
    cost_matrix = spzeros(T, n, n)
    AssignmentProblem{T}(cost_matrix)
end


"""
    get_cost_matrix(problem::AssignmentProblem{T}) where {T<:Real}

Return the cost matrix of the problem.
"""
function get_cost_matrix(problem::AssignmentProblem{T}) where {T<:Real}
    return problem.cost_matrix
end


"""
    get_cost(problem::AssignmentProblem{T}, n1::Int, n2::Int) where {T<:Real}

Return the cost of assigning element n1 to element n2.

# Arguments
- `problem::AssignmentProblem{T}` - the assignment problem
- `n1::Int` - index of an element from the first partition
- `n2::Int` - index of an element from the second partition

# Returns
- `T` - assignment cost
"""
function get_cost(problem::AssignmentProblem{T}, n1::Int, n2::Int) where {T<:Real}
    return problem.cost_matrix[n1, n2]
end


"""
    get_nr_of_elements_in_each_partition(problem::AssignmentProblem)

Return the number of elements in each partition (size of the cost matrix).
"""
function get_nr_of_elements_in_each_partition(problem::AssignmentProblem)
    return problem.nr_of_elements_in_each_partition
end


"""
    set_cost!(problem::AssignmentProblem{T}, n1::Int, n2::Int, cost::T) where {T<:Real}

Set the cost of assigning element n1 to element n2.

# Arguments
- `problem::AssignmentProblem{T}` - the assignment problem
- `n1::Int` - index of an element from the first partition
- `n2::Int` - index of an element from the second partition
- `cost::T` - assignment cost
"""
function set_cost!(problem::AssignmentProblem{T}, n1::Int, n2::Int, cost::T) where {T<:Real}
    problem.cost_matrix[n1, n2] = cost
end


"""
    compute_min_cost_assignment!(problem::AssignmentProblem{T}) where {T<:Real}

Compute the minimum-cost assignment for the given problem.

# Arguments
- `problem::AssignmentProblem{T}` - the assignment problem to solve

# Returns
- `(cost, assignments)` - a tuple containing the minimum cost and a list of matched pairs (row, column)

# Notes
- The computation uses the implementation from `Assignment.jl`.
- If the cost is 0 or less, an empty list of assignments is returned.
"""
function compute_min_cost_assignment!(problem::AssignmentProblem{T}) where {T<:Real}
    sol = find_best_assignment(get_cost_matrix(problem))

    if sol.cost > 0
        assignments = [(idx.I[1], idx.I[2]) for idx in sol]
    else
        assignments = Int[]
    end
    
    return sol.cost, assignments
end