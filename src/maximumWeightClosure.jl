using JuMP
using GLPK
using Graphs


"""
    MaximumWeightClosureProblem{T<:Real}

Struktura reprezentująca problem maksymalnego domknięcia ważonego (maximum weight closure).

# Pola
- `graph::DiGraph` - graf skierowany
- `weights::Dict{Int, T}` - słownik wag węzłów
- `sum_of_all_positive_weights::T` - suma wszystkich dodatnich wag

# Przykład
```julia
problem = MaximumWeightClosureProblem{Float64}(4)
set_weight!(problem, 1, 10.0)
set_weight!(problem, 2, -5.0)
add_edge_mwc!(problem, 1, 2)
weight, closure = compute_max_weight_closure!(problem)
```
"""
mutable struct MaximumWeightClosureProblem{T<:Real}
    graph::DiGraph
    weights::Dict{Int, T}
    sum_of_all_positive_weights::T

    function MaximumWeightClosureProblem{T}(graph::DiGraph, weights::Dict{Int, T}, sum_of_all_positive_weights::T) where {T<:Real}
        new(graph, weights, sum_of_all_positive_weights)
    end

    function MaximumWeightClosureProblem{T}(graph::DiGraph) where {T<:Real}
        MaximumWeightClosureProblem{T}(graph, Dict{Int, T}(), zero(T))
    end
end


"""
    MaximumWeightClosureProblem{T}(n::Int) where {T<:Real}

Konstruktor tworzący pusty problem maksymalnego domknięcia ważonego z zadaną liczbą wierzchołków.

# Argumenty
- `n::Int` - liczba wierzchołków w grafie

# Zwraca
- `MaximumWeightClosureProblem{T}` - nowy problem z pustym grafem i pustym słownikiem wag
"""
function MaximumWeightClosureProblem{T}(n::Int) where {T<:Real}
    MaximumWeightClosureProblem{T}(DiGraph(n))
end


"""
    get_problem_graph(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Zwraca graf problemu.
"""
function get_problem_graph(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    return problem.graph
end


"""
    get_weight(problem::MaximumWeightClosureProblem{T}, node::Int) where {T<:Real}

Zwraca wagę pojedynczego węzła.

# Argumenty
- `problem::MaximumWeightClosureProblem{T}` - problem domknięcia ważonego
- `node::Int` - indeks węzła

# Zwraca
- `T` - waga węzła (0 jeśli węzeł nie ma przypisanej wagi)
"""
function get_weight(problem::MaximumWeightClosureProblem{T}, node::Int) where {T<:Real}
    return get(problem.weights, node, zero(T))
end


"""
    get_nodes_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Zwraca słownik wag wszystkich węzłów.
"""
function get_nodes_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    return problem.weights
end


"""
    get_sum_of_all_positive_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Zwraca sumę wszystkich dodatnich wag węzłów.
"""
function get_sum_of_all_positive_weights(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    return problem.sum_of_all_positive_weights
end


"""
    set_weight!(problem::MaximumWeightClosureProblem{T}, node::Int, weight::T) where {T<:Real}

Ustawia wagę dla pojedynczego węzła.

# Argumenty
- `problem::MaximumWeightClosureProblem{T}` - problem domknięcia ważonego
- `node::Int` - indeks węzła
- `weight::T` - waga węzła

# Zwraca
- `MaximumWeightClosureProblem{T}` - zmodyfikowany problem

# Uwaga
- Jeśli waga jest dodatnia, zostanie dodana do sumy wszystkich dodatnich wag.
"""
function set_weight!(problem::MaximumWeightClosureProblem{T}, node::Int, weight::T) where {T<:Real}
    problem.weights[node] = weight
    if weight > 0
        problem.sum_of_all_positive_weights += weight
    end
    
    return problem
end


"""
    set_nodes_weights!(problem::MaximumWeightClosureProblem{T}, weights::Dict{Int, T}) where {T<:Real}

Ustawia wagi dla wielu węzłów za pomocą słownika.

# Argumenty
- `problem::MaximumWeightClosureProblem{T}` - problem domknięcia ważonego
- `weights::Dict{Int, T}` - słownik mapujący indeksy węzłów na ich wagi

# Zwraca
- `MaximumWeightClosureProblem{T}` - zmodyfikowany problem
"""
function set_nodes_weights!(problem::MaximumWeightClosureProblem{T}, weights::Dict{Int, T}) where {T<:Real}
    for (node, weight) in weights
        set_weight!(problem, node, weight)
    end
    return problem
end


"""
    add_edge_mwc!(problem::MaximumWeightClosureProblem{T}, u::Int, v::Int) where {T<:Real}

Dodaje krawędź do problemu maksymalnego domknięcia ważonego.

# Argumenty
- `problem::MaximumWeightClosureProblem{T}` - problem domknięcia ważonego
- `u::Int` - indeks węzła źródłowego
- `v::Int` - indeks węzła docelowego
"""
function add_edge_mwc!(problem::MaximumWeightClosureProblem{T}, u::Int, v::Int) where {T<:Real}
    add_edge!(get_problem_graph(problem), u, v)
end


"""
    compute_max_weight_closure!(problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Oblicza maksymalne domknięcie ważone dla zadanego problemu.

# Argumenty
- `problem::MaximumWeightClosureProblem{T}` - problem domknięcia ważonego do rozwiązania

# Zwraca
- `(closure_weight, closure_nodes)` - krotka zawierająca wagę domknięcia oraz wektor węzłów wchodzących w skład domknięcia

# Uwaga
- Do obliczeń używany jest solver GLPK z formułowaniem programowania całkowitoliczbowego.
- Domknięcie to zbiór węzłów, który zawiera wszystkie następniki każdego węzła ze zbioru.
- Dla pustego grafu zwracana jest para `(0, Int[])`.
"""
function compute_max_weight_closure!(problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    graph = get_problem_graph(problem)
    weights = get_nodes_weights(problem)

    if nv(graph) == 0
        return zero(T), Int[]
    end

    model = Model(GLPK.Optimizer)
    set_silent(model)

    @variable(model, x[1:nv(graph)], Bin)

    @objective(model, Max, sum(get_weight(problem, node) * x[node] for node in 1:nv(graph)))

    for u in 1:nv(graph)
        for v in outneighbors(graph, u)
            @constraint(model, x[u] <= x[v])
        end
    end

    optimize!(model)

    closure_nodes = [node for node in 1:nv(graph) if value(x[node]) > 0.5]
    if length(closure_nodes) > 0
        closure_weight = sum(get_weight(problem, node) for node in closure_nodes)
    else
        closure_weight = zero(T)
    end

    return closure_weight, closure_nodes
end