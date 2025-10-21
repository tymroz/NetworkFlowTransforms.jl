using Assignment
using SparseArrays


"""
    AssignmentProblem{T<:Real}

Struktura reprezentująca problem przypisania (assignment problem).

# Pola
- `cost_matrix::SparseMatrixCSC{T,Int}` - kwadratowa macierz kosztów
- `nr_of_elements_in_each_partition::Int` - liczba elementów w każdej partycji (rozmiar macierzy)

# Przykład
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

Konstruktor tworzący pusty problem przypisania z zadaną liczbą elementów w każdej partycji.

# Argumenty
- `n::Int` - liczba elementów w każdej partycji (rozmiar macierzy kosztów)

# Zwraca
- `AssignmentProblem{T}` - nowy problem z wyzerowaną macierzą kosztów
"""
function AssignmentProblem{T}(n::Int) where {T<:Real}
    cost_matrix = spzeros(T, n, n)
    AssignmentProblem{T}(cost_matrix)
end


"""
    get_cost_matrix(problem::AssignmentProblem{T}) where {T<:Real}

Zwraca macierz kosztów problemu.
"""
function get_cost_matrix(problem::AssignmentProblem{T}) where {T<:Real}
    return problem.cost_matrix
end


"""
    get_cost(problem::AssignmentProblem{T}, n1::Int, n2::Int) where {T<:Real}

Zwraca koszt przypisania elementu n1 do elementu n2.

# Argumenty
- `problem::AssignmentProblem{T}` - problem przypisania
- `n1::Int` - indeks elementu z pierwszej partycji
- `n2::Int` - indeks elementu z drugiej partycji

# Zwraca
- `T` - koszt przypisania
"""
function get_cost(problem::AssignmentProblem{T}, n1::Int, n2::Int) where {T<:Real}
    return problem.cost_matrix[n1, n2]
end


"""
    get_nr_of_elements_in_each_partition(problem::AssignmentProblem)

Zwraca liczbę elementów w każdej partycji (rozmiar macierzy kosztów).
"""
function get_nr_of_elements_in_each_partition(problem::AssignmentProblem)
    return problem.nr_of_elements_in_each_partition
end


"""
    set_cost!(problem::AssignmentProblem{T}, n1::Int, n2::Int, cost::T) where {T<:Real}

Ustawia koszt przypisania elementu n1 do elementu n2.

# Argumenty
- `problem::AssignmentProblem{T}` - problem przypisania
- `n1::Int` - indeks elementu z pierwszej partycji
- `n2::Int` - indeks elementu z drugiej partycji
- `cost::T` - koszt przypisania
"""
function set_cost!(problem::AssignmentProblem{T}, n1::Int, n2::Int, cost::T) where {T<:Real}
    problem.cost_matrix[n1, n2] = cost
end


"""
    compute_min_cost_assignment!(problem::AssignmentProblem{T}) where {T<:Real}

Oblicza minimalne koszty przypisania dla zadanego problemu.

# Argumenty
- `problem::AssignmentProblem{T}` - problem przypisania do rozwiązania

# Zwraca
- `(cost, assignments)` - krotka zawierająca minimalny koszt oraz listę par dopasowań (wiersz, kolumna)

# Uwaga
- Do obliczeń używana jest implementacja z `Assignment.jl`.
- Jeśli koszt wynosi 0 lub mniej, zwracana jest pusta lista przypisań.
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