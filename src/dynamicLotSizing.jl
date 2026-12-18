using JuMP
using GLPK
using Graphs
using GraphsFlows
using SparseArrays


"""
    DynamicLotSizingProblem{T<:Real}

Structure representing the dynamic lot-sizing problem.

In the dynamic lot-sizing problem we want to satisfy a given demand dⱼ in each of
K periods j = 1, 2, ..., K by producing xⱼ units in period j and/or drawing
from the inventory Iⱼ₋₁ carried over from the previous period.

# Fields
- `K::Int` - number of planning periods
- `demand::Vector{T}` - vector of demands for each period [d₁, d₂, ..., dₖ]
- `production_cost::Vector{T}` - vector of production costs for each period [c₁, c₂, ..., cₖ]
- `inventory_cost::Vector{T}` - vector of inventory holding costs for each period [h₁, h₂, ..., hₖ₋₁]
- `production_capacity::Vector{T}` - vector of production capacities for each period
- `inventory_capacity::Vector{T}` - vector of inventory capacities between periods

# Example
```julia
problem = DynamicLotSizingProblem{Float64}(5)
set_demands!(problem, [10.0, 15.0, 20.0, 12.0, 8.0])
set_production_costs!(problem, [5.0, 5.5, 5.2, 5.8, 5.3])
set_inventory_costs!(problem, [1.0, 1.0, 1.0, 1.0])
```
"""
mutable struct DynamicLotSizingProblem{T<:Real}
    K::Int
    demand::Vector{T}
    production_cost::Vector{T}
    inventory_cost::Vector{T}
    production_capacity::Vector{T}
    inventory_capacity::Vector{T}
    
    function DynamicLotSizingProblem{T}(K::Int) where {T<:Real}
        if K <= 0
            throw(ArgumentError("Number of periods K must be positive, got K=$K"))
        end
        
        demand = zeros(T, K)
        production_cost = zeros(T, K)
        inventory_cost = zeros(T, K - 1) 
        production_capacity = fill(T(1e9), K)  
        inventory_capacity = fill(T(1e9), K - 1) 
        
        new{T}(K, demand, production_cost, inventory_cost, production_capacity, inventory_capacity)
    end
end


"""
    get_number_of_periods(problem::DynamicLotSizingProblem)

Return the number of planning periods in the problem.

# Example
```julia
K = get_number_of_periods(problem)
```
"""
get_number_of_periods(problem::DynamicLotSizingProblem) = problem.K


"""
    get_demand(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}

Return the demand for the given period.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K)

# Returns
- `T` - demand in the period
"""
function get_demand(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    return problem.demand[period]
end


"""
    get_demands(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Return the vector of demands for all periods.
"""
get_demands(problem::DynamicLotSizingProblem{T}) where {T<:Real} = problem.demand


"""
    get_production_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}

Return the production cost for the given period.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K)
"""
function get_production_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    return problem.production_cost[period]
end


"""
    get_production_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Return the vector of production costs for all periods.
"""
get_production_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real} = problem.production_cost


"""
    get_inventory_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}

Return the cost of holding inventory from the given period to the next one.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K-1)
"""
function get_inventory_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}
    if !(1 <= period <= problem.K - 1)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K - 1)"))
    end
    return problem.inventory_cost[period]
end


"""
    get_inventory_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Return the vector of inventory holding costs for all periods.
"""
get_inventory_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real} = problem.inventory_cost


"""
    set_demand!(problem::DynamicLotSizingProblem{T}, period::Int, demand::T) where {T<:Real}

Set the demand for a single period.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K)
- `demand::T` - demand in the period

# Example
```julia
set_demand!(problem, 1, 10.0)
```
"""
function set_demand!(problem::DynamicLotSizingProblem{T}, period::Int, demand::T) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    if demand < 0
        throw(ArgumentError("Demand must be non-negative, got demand=$demand"))
    end
    problem.demand[period] = demand
    return nothing
end


"""
    set_demands!(problem::DynamicLotSizingProblem{T}, demands::Vector{T}) where {T<:Real}

Set the demands for all periods at once.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `demands::Vector{T}` - vector of demands of length K

# Example
```julia
set_demands!(problem, [10.0, 15.0, 20.0, 12.0, 8.0])
```
"""
function set_demands!(problem::DynamicLotSizingProblem{T}, demands::Vector{T}) where {T<:Real}
    if length(demands) != problem.K
        throw(ArgumentError("Demands vector length must equal K: length=$(length(demands)), K=$(problem.K)"))
    end
    if any(d -> d < 0, demands)
        throw(ArgumentError("All demands must be non-negative"))
    end
    problem.demand .= demands
    return nothing
end


"""
    set_production_cost!(problem::DynamicLotSizingProblem{T}, period::Int, cost::T) where {T<:Real}

Set the production cost for a single period.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K)
- `cost::T` - unit production cost

# Example
```julia
set_production_cost!(problem, 1, 5.0)
```
"""
function set_production_cost!(problem::DynamicLotSizingProblem{T}, period::Int, cost::T) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    problem.production_cost[period] = cost
    return nothing
end


"""
    set_production_costs!(problem::DynamicLotSizingProblem{T}, costs::Vector{T}) where {T<:Real}

Set the production costs for all periods at once.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `costs::Vector{T}` - vector of production costs of length K

# Example
```julia
set_production_costs!(problem, [5.0, 5.5, 5.2, 5.8, 5.3])
```
"""
function set_production_costs!(problem::DynamicLotSizingProblem{T}, costs::Vector{T}) where {T<:Real}
    if length(costs) != problem.K
        throw(ArgumentError("Costs vector length must equal K: length=$(length(costs)), K=$(problem.K)"))
    end
    problem.production_cost .= costs
    return nothing
end


"""
    set_inventory_cost!(problem::DynamicLotSizingProblem{T}, period::Int, cost::T) where {T<:Real}

Set the cost of holding inventory from the given period to the next one.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K-1)
- `cost::T` - unit inventory holding cost

# Example
```julia
set_inventory_cost!(problem, 1, 1.0)
```
"""
function set_inventory_cost!(problem::DynamicLotSizingProblem{T}, period::Int, cost::T) where {T<:Real}
    if !(1 <= period <= problem.K - 1)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K - 1)"))
    end
    problem.inventory_cost[period] = cost
    return nothing
end


"""
    set_inventory_costs!(problem::DynamicLotSizingProblem{T}, costs::Vector{T}) where {T<:Real}

Set the inventory holding costs for all periods at once.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `costs::Vector{T}` - vector of inventory holding costs of length K-1

# Example
```julia
set_inventory_costs!(problem, [1.0, 1.0, 1.0, 1.0])
```
"""
function set_inventory_costs!(problem::DynamicLotSizingProblem{T}, costs::Vector{T}) where {T<:Real}
    if length(costs) != problem.K - 1
        throw(ArgumentError("Costs vector length must equal K-1: length=$(length(costs)), K-1=$(problem.K - 1)"))
    end
    problem.inventory_cost .= costs
    return nothing
end


"""
    set_production_capacity!(problem::DynamicLotSizingProblem{T}, period::Int, capacity::T) where {T<:Real}

Set the production capacity for a single period.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K)
- `capacity::T` - production capacity in the period
"""
function set_production_capacity!(problem::DynamicLotSizingProblem{T}, period::Int, capacity::T) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    if capacity < 0
        throw(ArgumentError("Capacity must be non-negative, got capacity=$capacity"))
    end
    problem.production_capacity[period] = capacity
    return nothing
end


"""
    set_production_capacities!(problem::DynamicLotSizingProblem{T}, capacities::Vector{T}) where {T<:Real}

Set the production capacities for all periods at once.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `capacities::Vector{T}` - vector of capacities of length K
"""
function set_production_capacities!(problem::DynamicLotSizingProblem{T}, capacities::Vector{T}) where {T<:Real}
    if length(capacities) != problem.K
        throw(ArgumentError("Capacities vector length must equal K: length=$(length(capacities)), K=$(problem.K)"))
    end
    if any(c -> c < 0, capacities)
        throw(ArgumentError("All capacities must be non-negative"))
    end
    problem.production_capacity .= capacities
    return nothing
end


"""
    set_inventory_capacity!(problem::DynamicLotSizingProblem{T}, period::Int, capacity::T) where {T<:Real}

Set the inventory capacity between the given period and the next one.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `period::Int` - period number (1..K-1)
- `capacity::T` - inventory capacity
"""
function set_inventory_capacity!(problem::DynamicLotSizingProblem{T}, period::Int, capacity::T) where {T<:Real}
    if !(1 <= period <= problem.K - 1)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K - 1)"))
    end
    if capacity < 0
        throw(ArgumentError("Capacity must be non-negative, got capacity=$capacity"))
    end
    problem.inventory_capacity[period] = capacity
    return nothing
end


"""
    set_inventory_capacities!(problem::DynamicLotSizingProblem{T}, capacities::Vector{T}) where {T<:Real}

Set the inventory capacities for all periods at once.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the lot-sizing problem
- `capacities::Vector{T}` - vector of capacities of length K-1
"""
function set_inventory_capacities!(problem::DynamicLotSizingProblem{T}, capacities::Vector{T}) where {T<:Real}
    if length(capacities) != problem.K - 1
        throw(ArgumentError("Capacities vector length must equal K-1: length=$(length(capacities)), K-1=$(problem.K - 1)"))
    end
    if any(c -> c < 0, capacities)
        throw(ArgumentError("All capacities must be non-negative"))
    end
    problem.inventory_capacity .= capacities
    return nothing
end


"""
    compute_dynamic_lot_sizing!(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Solve the dynamic lot-sizing problem using linear programming with JuMP and GLPK.

# Arguments
- `problem::DynamicLotSizingProblem{T}` - the problem to solve

# Returns
- `(total_cost, production, inventory)` - a tuple containing:
  - `total_cost` - optimal total cost
  - `production` - vector of production levels xⱼ for periods 1..K
  - `inventory` - vector of inventory levels Iⱼ at the end of periods 1..K-1

# Example
```julia
problem = DynamicLotSizingProblem{Float64}(5)
set_demands!(problem, [10.0, 15.0, 20.0, 12.0, 8.0])
set_production_costs!(problem, [5.0, 5.5, 5.2, 5.8, 5.3])
set_inventory_costs!(problem, [1.0, 1.0, 1.0, 1.0])

cost, prod, inv = compute_dynamic_lot_sizing!(problem)
println("Optimal total cost: ", cost)
println("Production in each period: ", prod)
println("Inventory at the end of each period: ", inv)
```
"""
function compute_dynamic_lot_sizing!(problem::DynamicLotSizingProblem{T}) where {T<:Real}
    K = problem.K
    
    model = Model(GLPK.Optimizer)
    set_silent(model)
    
    @variable(model, 0 <= x[j=1:K] <= problem.production_capacity[j]) 
    @variable(model, 0 <= I[j=1:K-1] <= problem.inventory_capacity[j])  
    
    @objective(model, Min, 
        sum(problem.production_cost[j] * x[j] for j in 1:K) +
        sum(problem.inventory_cost[j] * I[j] for j in 1:(K-1))
    )
    
    @constraint(model, balance_1, x[1] == problem.demand[1] + I[1])
    
    for j in 2:(K-1)
        @constraint(model, I[j-1] + x[j] == problem.demand[j] + I[j])
    end
    
    if K > 1
        @constraint(model, balance_K, I[K-1] + x[K] == problem.demand[K])
    else
        delete(model, balance_1)
        @constraint(model, x[1] == problem.demand[1])
    end
    
    optimize!(model)
    
    if termination_status(model) != MOI.OPTIMAL
        error("The model did not find an optimal solution. Status: $(termination_status(model))")
    end
    
    total_cost = objective_value(model)
    production = value.(x)
    inventory = K > 1 ? value.(I) : T[]
    
    return total_cost, production, inventory
end