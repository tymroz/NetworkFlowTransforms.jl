using JuMP
using GLPK
using Graphs
using GraphsFlows
using SparseArrays


"""
    DynamicLotSizingProblem{T<:Real}

Struktura reprezentująca problem dynamic lot-sizing.

W problemie dynamic lot-sizing chcemy zaspokoić określone zapotrzebowanie dⱼ dla każdego
z K okresów j = 1, 2, ..., K poprzez produkcję w ilości xⱼ w okresie j i/lub czerpanie
z zapasów Iⱼ₋₁ przeniesionych z poprzedniego okresu.

# Pola
- `K::Int` - liczba okresów planowania
- `demand::Vector{T}` - wektor zapotrzebowań dla każdego okresu [d₁, d₂, ..., dₖ]
- `production_cost::Vector{T}` - wektor kosztów produkcji dla każdego okresu [c₁, c₂, ..., cₖ]
- `inventory_cost::Vector{T}` - wektor kosztów magazynowania dla każdego okresu [h₁, h₂, ..., hₖ₋₁]
- `production_capacity::Vector{T}` - wektor przepustowości produkcji dla każdego okresu
- `inventory_capacity::Vector{T}` - wektor przepustowości magazynowych między okresami

# Przykład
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

Zwraca liczbę okresów planowania w problemie.

# Przykład
```julia
K = get_number_of_periods(problem)
```
"""
get_number_of_periods(problem::DynamicLotSizingProblem) = problem.K


"""
    get_demand(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}

Zwraca zapotrzebowanie dla danego okresu.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K)

# Zwraca
- `T` - zapotrzebowanie w okresie
"""
function get_demand(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    return problem.demand[period]
end


"""
    get_demands(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Zwraca wektor zapotrzebowań dla wszystkich okresów.
"""
get_demands(problem::DynamicLotSizingProblem{T}) where {T<:Real} = problem.demand


"""
    get_production_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}

Zwraca koszt produkcji dla danego okresu.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K)
"""
function get_production_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}
    if !(1 <= period <= problem.K)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K)"))
    end
    return problem.production_cost[period]
end


"""
    get_production_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Zwraca wektor kosztów produkcji dla wszystkich okresów.
"""
get_production_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real} = problem.production_cost


"""
    get_inventory_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}

Zwraca koszt magazynowania z okresu do okresu następnego.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K-1)
"""
function get_inventory_cost(problem::DynamicLotSizingProblem{T}, period::Int) where {T<:Real}
    if !(1 <= period <= problem.K - 1)
        throw(ArgumentError("Period out of range: period=$period, valid range is 1..$(problem.K - 1)"))
    end
    return problem.inventory_cost[period]
end


"""
    get_inventory_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Zwraca wektor kosztów magazynowania dla wszystkich okresów.
"""
get_inventory_costs(problem::DynamicLotSizingProblem{T}) where {T<:Real} = problem.inventory_cost


"""
    set_demand!(problem::DynamicLotSizingProblem{T}, period::Int, demand::T) where {T<:Real}

Ustawia zapotrzebowanie dla pojedynczego okresu.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K)
- `demand::T` - zapotrzebowanie w okresie

# Przykład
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

Ustawia zapotrzebowania dla wszystkich okresów jednocześnie.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `demands::Vector{T}` - wektor zapotrzebowań o długości K

# Przykład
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

Ustawia koszt produkcji dla pojedynczego okresu.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K)
- `cost::T` - koszt jednostkowy produkcji

# Przykład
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

Ustawia koszty produkcji dla wszystkich okresów jednocześnie.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `costs::Vector{T}` - wektor kosztów produkcji o długości K

# Przykład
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

Ustawia koszt magazynowania z danego okresu do okresu następnego.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K-1)
- `cost::T` - koszt jednostkowy magazynowania

# Przykład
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

Ustawia koszty magazynowania dla wszystkich okresów jednocześnie.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `costs::Vector{T}` - wektor kosztów magazynowania o długości K-1

# Przykład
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

Ustawia przepustowość produkcji dla pojedynczego okresu.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K)
- `capacity::T` - przepustowość produkcji w okresie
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

Ustawia przepustowości produkcji dla wszystkich okresów jednocześnie.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `capacities::Vector{T}` - wektor przepustowości o długości K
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

Ustawia przepustowość magazynową między okresem a okresem następnym.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `period::Int` - numer okresu (1..K-1)
- `capacity::T` - przepustowość magazynowa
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

Ustawia przepustowości magazynowe dla wszystkich okresów jednocześnie.

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem lot-sizing
- `capacities::Vector{T}` - wektor przepustowości o długości K-1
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
    solve_dynamic_lot_sizing(problem::DynamicLotSizingProblem{T}) where {T<:Real}

Rozwiązuje problem dynamic lot-sizing używając programowania liniowego z JuMP i GLPK.

Model matematyczny:
```
minimize: Σⱼ(cⱼ·xⱼ) + Σⱼ(hⱼ·Iⱼ)
subject to:
    I₀ = 0                           (początkowy zapas)
    Iⱼ₋₁ + xⱼ = dⱼ + Iⱼ   ∀j=1..K    (bilans w każdym okresie)
    Iₖ = 0                           (końcowy zapas)
    0 ≤ xⱼ ≤ uⱼ           ∀j=1..K    (ograniczenia produkcji)
    0 ≤ Iⱼ ≤ vⱼ           ∀j=1..K-1  (ograniczenia magazynowe)
```

gdzie:
- xⱼ = produkcja w okresie j
- Iⱼ = zapas na końcu okresu j
- dⱼ = zapotrzebowanie w okresie j
- cⱼ = koszt jednostkowy produkcji w okresie j
- hⱼ = koszt jednostkowy magazynowania z okresu j do j+1
- uⱼ = przepustowość produkcji w okresie j
- vⱼ = przepustowość magazynowa między okresami j i j+1

# Argumenty
- `problem::DynamicLotSizingProblem{T}` - problem do rozwiązania

# Zwraca
- `(total_cost, production, inventory)` - krotka zawierająca:
  - `total_cost` - całkowity koszt optymalny
  - `production` - wektor poziomów produkcji xⱼ dla okresów 1..K
  - `inventory` - wektor poziomów zapasów Iⱼ na końcu okresów 1..K-1

# Przykład
```julia
problem = DynamicLotSizingProblem{Float64}(5)
set_demands!(problem, [10.0, 15.0, 20.0, 12.0, 8.0])
set_production_costs!(problem, [5.0, 5.5, 5.2, 5.8, 5.3])
set_inventory_costs!(problem, [1.0, 1.0, 1.0, 1.0])

cost, prod, inv = solve_dynamic_lot_sizing(problem)
println("Optymalny koszt całkowity: ", cost)
println("Produkcja w każdym okresie: ", prod)
println("Zapasy na koniec okresów: ", inv)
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
        error("Model nie znalazł optymalnego rozwiązania. Status: $(termination_status(model))")
    end
    
    total_cost = objective_value(model)
    production = value.(x)
    inventory = K > 1 ? value.(I) : T[]
    
    return total_cost, production, inventory
end