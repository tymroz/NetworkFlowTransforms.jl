using Knapsacks


"""
    KnapsackProblem{T<:Real}

Structure representing the 0-1 knapsack problem.

# Fields
- `nr_of_elements::Int` - number of items to consider
- `capacity::T` - knapsack capacity
- `utilities::AbstractVector{T}` - vector of item utilities (values)
- `weights::AbstractVector{T}` - vector of item weights

# Example
```julia
problem = KnapsackProblem{Int64}(3, 10)
set_utility!(problem, 1, 5)
set_weight!(problem, 1, 2)
optimal, selected = compute_knapsack!(problem)
```
"""
mutable struct KnapsackProblem{T<:Real}
    nr_of_elements::Int
    capacity::T
    utilities::AbstractVector{T}
    weights::AbstractVector{T}

    function KnapsackProblem{T}(nr_of_elements::Int, capacity::T, utilities::AbstractVector{T}, weights::AbstractVector{T}) where {T<:Real}
        new(nr_of_elements, capacity, utilities, weights)
    end
end


"""
    KnapsackProblem{T}(nr_of_elements::Int, capacity::T) where {T<:Real}

Construct a knapsack problem with the given number of items and capacity.

# Arguments
- `nr_of_elements::Int` - number of items to consider
- `capacity::T` - knapsack capacity

# Returns
- `KnapsackProblem{T}` - a new problem with uninitialized utility and weight vectors
"""
function KnapsackProblem{T}(nr_of_elements::Int, capacity::T) where {T<:Real}
    utilities = Vector{T}(undef, nr_of_elements)
    weights = Vector{T}(undef, nr_of_elements)
    KnapsackProblem{T}(nr_of_elements, capacity, utilities, weights)
end


"""
    get_nr_of_elements(knp_problem::KnapsackProblem{T}) where {T<:Real}

Return the number of items in the problem.
"""
function get_nr_of_elements(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.nr_of_elements
end


"""
    get_capacity(knp_problem::KnapsackProblem{T}) where {T<:Real}

Return the knapsack capacity.
"""
function get_capacity(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.capacity
end


"""
    get_utilities(knp_problem::KnapsackProblem{T}) where {T<:Real}

Return the vector of utilities of all items.
"""
function get_utilities(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.utilities
end


"""
    get_utility(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}

Return the utility of a single item.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `node::Int` - item index

# Returns
- `T` - item utility
"""
function get_utility(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}
    return knp_problem.utilities[node]
end


"""
    get_weights(knp_problem::KnapsackProblem{T}) where {T<:Real}

Return the vector of weights of all items.
"""
function get_weights(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.weights
end


"""
    get_weight(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}

Return the weight of a single item.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `node::Int` - item index

# Returns
- `T` - item weight
"""
function get_weight(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}
    return knp_problem.weights[node]
end


"""
    set_capacity!(knp_problem::KnapsackProblem{T}, new_capacity::T) where {T<:Real}

Set a new knapsack capacity.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `new_capacity::T` - new knapsack capacity
"""
function set_capacity!(knp_problem::KnapsackProblem{T}, new_capacity::T) where {T<:Real}
    knp_problem.capacity = new_capacity
end


"""
    set_utilities!(knp_problem::KnapsackProblem{T}, new_utilities::AbstractVector{T}) where {T<:Real}

Set the utilities of all items using a vector.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `new_utilities::AbstractVector{T}` - vector of new utilities
"""
function set_utilities!(knp_problem::KnapsackProblem{T}, new_utilities::AbstractVector{T}) where {T<:Real}
    knp_problem.utilities = new_utilities
end


"""
    set_utility!(knp_problem::KnapsackProblem{T}, node::Int, new_ut::T) where {T<:Real}

Set the utility of a single item.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `node::Int` - item index
- `new_ut::T` - new item utility
"""
function set_utility!(knp_problem::KnapsackProblem{T}, node::Int, new_ut::T) where {T<:Real}
    knp_problem.utilities[node] = new_ut
end


"""
    set_weights!(knp_problem::KnapsackProblem{T}, new_weights::AbstractVector{T}) where {T<:Real}

Set the weights of all items using a vector.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `new_weights::AbstractVector{T}` - vector of new weights
"""
function set_weights!(knp_problem::KnapsackProblem{T}, new_weights::AbstractVector{T}) where {T<:Real}
    knp_problem.weights = new_weights
end


"""
    set_weight!(knp_problem::KnapsackProblem{T}, node::Int, new_wei) where {T<:Real}

Set the weight of a single item.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem
- `node::Int` - item index
- `new_wei` - new item weight
"""
function set_weight!(knp_problem::KnapsackProblem{T}, node::Int, new_wei::T) where {T<:Real}
    knp_problem.weights[node] = new_wei
end


"""
    compute_knapsack!(knp_problem::KnapsackProblem{T}) where {T<:Real}

Compute an optimal solution of the knapsack problem.

# Arguments
- `knp_problem::KnapsackProblem{T}` - the knapsack problem to solve

# Returns
- `(optimal, selected)` - a tuple containing the optimal total utility and a vector of indices of the selected items

# Notes
- The computation uses the dynamic programming implementation from `Knapsacks.jl`.
"""
function compute_knapsack!(knp_problem::KnapsackProblem{T}) where {T<:Real}
    data = Knapsack(get_capacity(knp_problem), get_weights(knp_problem), get_utilities(knp_problem))

    optimal, selected = solveKnapsack(data, :DynamicProgramming)

    return optimal, selected
end