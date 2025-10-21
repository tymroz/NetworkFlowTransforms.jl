using Knapsacks


"""
    KnapsackProblem{T<:Real}

Struktura reprezentująca problem plecakowy (knapsack problem).

# Pola
- `nr_of_elements::Int` - liczba elementów do rozważenia
- `capacity::T` - pojemność plecaka
- `utilities::AbstractVector{T}` - wektor użyteczności (wartości) elementów
- `weights::AbstractVector{T}` - wektor wag elementów

# Przykład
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

Konstruktor tworzący problem plecakowy z zadaną liczbą elementów i pojemnością.

# Argumenty
- `nr_of_elements::Int` - liczba elementów do rozważenia
- `capacity::T` - pojemność plecaka

# Zwraca
- `KnapsackProblem{T}` - nowy problem z niezainicjalizowanymi wektorami użyteczności i wag
"""
function KnapsackProblem{T}(nr_of_elements::Int, capacity::T) where {T<:Real}
    utilities = Vector{T}(undef, nr_of_elements)
    weights = Vector{T}(undef, nr_of_elements)
    KnapsackProblem{T}(nr_of_elements, capacity, utilities, weights)
end


"""
    get_nr_of_elements(knp_problem::KnapsackProblem{T}) where {T<:Real}

Zwraca liczbę elementów w problemie.
"""
function get_nr_of_elements(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.nr_of_elements
end


"""
    get_capacity(knp_problem::KnapsackProblem{T}) where {T<:Real}

Zwraca pojemność plecaka.
"""
function get_capacity(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.capacity
end


"""
    get_utilities(knp_problem::KnapsackProblem{T}) where {T<:Real}

Zwraca wektor użyteczności wszystkich elementów.
"""
function get_utilities(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.utilities
end


"""
    get_utility(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}

Zwraca użyteczność pojedynczego elementu.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `node::Int` - indeks elementu

# Zwraca
- `T` - użyteczność elementu
"""
function get_utility(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}
    return knp_problem.utilities[node]
end


"""
    get_weights(knp_problem::KnapsackProblem{T}) where {T<:Real}

Zwraca wektor wag wszystkich elementów.
"""
function get_weights(knp_problem::KnapsackProblem{T}) where {T<:Real}
    return knp_problem.weights
end


"""
    get_weight(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}

Zwraca wagę pojedynczego elementu.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `node::Int` - indeks elementu

# Zwraca
- `T` - waga elementu
"""
function get_weight(knp_problem::KnapsackProblem{T}, node::Int) where {T<:Real}
    return knp_problem.weights[node]
end


"""
    set_capacity!(knp_problem::KnapsackProblem{T}, new_capacity::T) where {T<:Real}

Ustawia nową pojemność plecaka.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `new_capacity::T` - nowa pojemność plecaka
"""
function set_capacity!(knp_problem::KnapsackProblem{T}, new_capacity::T) where {T<:Real}
    knp_problem.capacity = new_capacity
end


"""
    set_utilities!(knp_problem::KnapsackProblem{T}, new_utilities::AbstractVector{T}) where {T<:Real}

Ustawia użyteczności wszystkich elementów za pomocą wektora.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `new_utilities::AbstractVector{T}` - wektor nowych użyteczności
"""
function set_utilities!(knp_problem::KnapsackProblem{T}, new_utilities::AbstractVector{T}) where {T<:Real}
    knp_problem.utilities = new_utilities
end


"""
    set_utility!(knp_problem::KnapsackProblem{T}, node::Int, new_ut::T) where {T<:Real}

Ustawia użyteczność dla pojedynczego elementu.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `node::Int` - indeks elementu
- `new_ut::T` - nowa użyteczność elementu
"""
function set_utility!(knp_problem::KnapsackProblem{T}, node::Int, new_ut::T) where {T<:Real}
    knp_problem.utilities[node] = new_ut
end


"""
    set_weights!(knp_problem::KnapsackProblem{T}, new_weights::AbstractVector{T}) where {T<:Real}

Ustawia wagi wszystkich elementów za pomocą wektora.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `new_weights::AbstractVector{T}` - wektor nowych wag
"""
function set_weights!(knp_problem::KnapsackProblem{T}, new_weights::AbstractVector{T}) where {T<:Real}
    knp_problem.weights = new_weights
end


"""
    set_weight!(knp_problem::KnapsackProblem{T}, node::Int, new_wei) where {T<:Real}

Ustawia wagę dla pojedynczego elementu.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy
- `node::Int` - indeks elementu
- `new_wei` - nowa waga elementu
"""
function set_weight!(knp_problem::KnapsackProblem{T}, node::Int, new_wei::T) where {T<:Real}
    knp_problem.weights[node] = new_wei
end


"""
    compute_knapsack!(knp_problem::KnapsackProblem{T}) where {T<:Real}

Oblicza optymalne rozwiązanie problemu plecakowego.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy do rozwiązania

# Zwraca
- `(optimal, selected)` - krotka zawierająca optymalną wartość użyteczności oraz wektor indeksów wybranych elementów

# Uwaga
- Do obliczeń używana jest implementacja algorytmu programowania dynamicznego z `Knapsacks.jl`.
"""
function compute_knapsack!(knp_problem::KnapsackProblem{T}) where {T<:Real}
    data = Knapsack(get_capacity(knp_problem), get_weights(knp_problem), get_utilities(knp_problem))

    optimal, selected = solveKnapsack(data, :DynamicProgramming)

    return optimal, selected
end