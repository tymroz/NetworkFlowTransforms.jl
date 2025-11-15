# Struktury problemów i funkcje pomocnicze
Sekcja zawiera infomacje na temat zaimplementowanych struktur problemów optymalizacji dyskretnej oraz funkcji pomocniczych przypisanych do każdej z tych struktur.

---

## Problem Przepływu o Minimalnym Koszcie
Moduł `minCostFlow.jl` implementuje strukturę i funkcje do rozwiązywania problemu minimum cost flow w sieciach przepływowych. Wykorzystuje bibliotekę `GraphsFlows.jl` oraz solver `GLPK` do optymalizacji.


```@docs
MinCostFlowProblem
MinCostFlowProblem(::Int)
get_problem_graph(::MinCostFlowProblem{T}) where T<:Real
get_source(::MinCostFlowProblem)
get_sink(::MinCostFlowProblem)

get_node_demand(::MinCostFlowProblem{T}, ::Int) where T<:Real
get_nodes_demand_vector(::MinCostFlowProblem{T}) where T<:Real

get_edge_capacity_matrix(::MinCostFlowProblem{T}) where T<:Real
get_edge_cost_matrix(::MinCostFlowProblem{T}) where T<:Real

set_source!(::MinCostFlowProblem, ::Int)
set_sink!(::MinCostFlowProblem, ::Int)

set_node_demand!(::MinCostFlowProblem{T}, ::Int, ::T) where T<:Real
set_nodes_demands!(::MinCostFlowProblem{T}, ::AbstractVector{T}) where T<:Real

set_edge_capacity!(::MinCostFlowProblem{T}, ::Int, ::Int, ::T) where T<:Real
set_edges_capacities!(::MinCostFlowProblem{T}, ::AbstractMatrix{T}) where T<:Real

set_edge_cost!(::MinCostFlowProblem{T}, ::Int, ::Int, ::T) where T<:Real
set_edges_costs!(::MinCostFlowProblem{T}, ::AbstractMatrix{T}) where T<:Real

add_edge_mcf!(::MinCostFlowProblem{T}, ::Int, ::Int, ::T, ::T) where T<:Real

compute_min_cost_flow!(::MinCostFlowProblem{T}) where T<:Real
```

Przykład użycia

```julia
# Tworzenie problemu z 4 węzłami
problem = MinCostFlowProblem{Float64}(4)

# Dodawanie krawędzi: węzeł_źródłowy, węzeł_docelowy, przepustowość, koszt
add_edge_mcf!(problem, 1, 2, 10.0, 2.0)
add_edge_mcf!(problem, 1, 3, 10.0, 3.0)
add_edge_mcf!(problem, 2, 4, 10.0, 1.0)
add_edge_mcf!(problem, 3, 4, 10.0, 1.0)

# Ustawianie zapotrzebowań
set_node_demand!(problem, 1, -10.0)   # źródło: dostarcza 10 jednostek
set_node_demand!(problem, 4, 10.0)  # ujście: odbiera 10 jednostek

# Ustawianie węzłów źródłowego i ujściowego
set_source!(problem, 1)
set_sink!(problem, 4)

# Rozwiązanie problemu
cost, flow = compute_min_cost_flow!(problem)
```

---

## Problem Maksymalnego Przepływu
Moduł `maxFlow.jl` implementuje strukturę i funkcje do rozwiązywania problemu maksymalnego przepływu w sieciach przepływowych. Wykorzystuje bibliotekę `GraphsFlows.jl` do obliczeń (Edmonds-Karp).

```@docs
MaxFlowProblem
MaxFlowProblem(::Int)
get_problem_graph(::MaxFlowProblem{T}) where T<:Real
get_source(::MaxFlowProblem)
get_sink(::MaxFlowProblem)

get_capacity_matrix(::MaxFlowProblem{T}) where T<:Real

set_source!(::MaxFlowProblem, ::Int)
set_sink!(::MaxFlowProblem, ::Int)

add_edge_mf!(::MaxFlowProblem{T}, ::Int, ::Int, ::T) where T<:Real

set_edge_capacity!(::MaxFlowProblem{T}, ::Int, ::Int, ::T) where T<:Real
set_edges_capacities!(::MaxFlowProblem{T}, ::AbstractMatrix{T}) where T<:Real

compute_max_flow!(::MaxFlowProblem{T}) where T<:Real
```

Przykład użycia

```julia
# Tworzenie problemu z 4 węzłami
problem = MaxFlowProblem{Float64}(4)

# Dodawanie krawędzi: węzeł_źródłowy, węzeł_docelowy, przepustowość
add_edge_mf!(problem, 1, 2, 10.0)
add_edge_mf!(problem, 1, 3, 10.0)
add_edge_mf!(problem, 2, 4, 10.0)
add_edge_mf!(problem, 3, 4, 10.0)

# Ustawianie węzłów źródłowego i ujściowego
set_source!(problem, 1)
set_sink!(problem, 4)

# Rozwiązanie problemu
max_flow, flow = compute_max_flow!(problem)
```

---

## Problem Najkrótszej Ścieżki
Moduł `shortestPath.jl` implementuje strukturę i funkcje do modelowania problemu najkrótszej ścieżki w grafie skierowanym.

```@docs
ShortestPathProblem
ShortestPathProblem(::Int)
get_problem_graph(::ShortestPathProblem{T}) where T<:Real
get_weights_matrix(::ShortestPathProblem{T}) where T<:Real
get_edge_weight(::ShortestPathProblem{T}, ::Int, ::Int) where T<:Real
set_edge_weight!(::ShortestPathProblem{T}, ::Int, ::Int, ::T) where T<:Real
set_edges_weights!(::ShortestPathProblem{T}, ::AbstractMatrix{T}) where T<:Real
add_edge_sp!(::ShortestPathProblem{T}, ::Int, ::Int, ::T) where T<:Real
get_source(::ShortestPathProblem{T}) where T<:Real
get_target(::ShortestPathProblem{T}) where T<:Real
set_source!(::ShortestPathProblem{T}, ::Int) where T<:Real
set_target!(::ShortestPathProblem{T}, ::Int) where T<:Real
compute_shortest_path!(::ShortestPathProblem{T}, ::Bool) where T<:Real
```

Przykład użycia

```julia
# Tworzenie problemu z 5 węzłami
problem = ShortestPathProblem{Float64}(5)

# Dodawanie krawędzi z wagami
add_edge_sp!(problem, 1, 2, 2.0)
add_edge_sp!(problem, 2, 3, 1.5)
add_edge_sp!(problem, 3, 5, 2.0)
add_edge_sp!(problem, 1, 4, 4.0)
add_edge_sp!(problem, 4, 5, 1.0)

# Ustawianie źródła i celu
set_source!(problem, 1)
set_target!(problem, 5)

# Obliczenie najkrótszej odległości
dist = compute_shortest_path!(problem, false)
```

---

## Problem Przydziału
Moduł `assignment.jl` implementuje strukturę i funkcje do modelowania problemu przydziału.

```@docs
AssignmentProblem
AssignmentProblem(::Int)
get_cost_matrix(::AssignmentProblem{T}) where T<:Real
get_cost(::AssignmentProblem{T}, ::Int, ::Int) where T<:Real
get_nr_of_elements_in_each_partition(::AssignmentProblem)
set_cost!(::AssignmentProblem{T}, ::Int, ::Int, ::T) where T<:Real
compute_min_cost_assignment!(::AssignmentProblem{T}) where T<:Real
```

Przykład użycia

```julia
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
```

---

## Problem Maksymalnego Skojarzenia w Grafie Dwudzielnym
Moduł `bipartiteMathcing.jl` implementuje strukturę i funkcje do modelowania problemu maksymalnego skojarzenia w grafie dwudzielnym.

```@docs
BipartiteCardinalityMatchingProblem
BipartiteCardinalityMatchingProblem(::Int)
add_edge_between_partitions!(::BipartiteCardinalityMatchingProblem{T}, ::Int, ::Int) where {T<:Real}
get_problem_graph(::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}
compute_matching!(::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}
```

---

## Problem Domknięcia o Maksymalnej Wadze
Moduł `maximumWeightClosure.jl` implementuje strukturę i funkcje do modelowania problemu dommknięcia o maksymalnej wadze.

```@docs
MaximumWeightClosureProblem
MaximumWeightClosureProblem(::Int)
get_problem_graph(::MaximumWeightClosureProblem{T}) where {T<:Real}
get_weight(::MaximumWeightClosureProblem{T}, ::Int) where {T<:Real}
get_nodes_weights(::MaximumWeightClosureProblem{T}) where {T<:Real}
get_sum_of_all_positive_weights(::MaximumWeightClosureProblem{T}) where {T<:Real}
set_weight!(::MaximumWeightClosureProblem{T}, ::Int, ::T) where {T<:Real}
set_nodes_weights!(::MaximumWeightClosureProblem{T}, ::Dict{Int, T}) where {T<:Real}
add_edge_mwc!(::MaximumWeightClosureProblem{T}, ::Int, ::Int) where {T<:Real}
compute_max_weight_closure!(::MaximumWeightClosureProblem{T}) where {T<:Real}
```

Przykład użycia

```julia
mwc = MaximumWeightClosureProblem{Int}( DiGraph(5) )
add_edge_mwc!(mwc, 1, 2)
add_edge_mwc!(mwc, 1, 4)
add_edge_mwc!(mwc, 3, 4)
add_edge_mwc!(mwc, 2, 5)
add_edge_mwc!(mwc, 4, 5)
set_weight!(mwc, 1, 8)
set_weight!(mwc, 2, -9)
set_weight!(mwc, 3, 7)
set_weight!(mwc, 4, 0)
set_weight!(mwc, 5, 10)

w, n = compute_max_weight_closure!(mwc)
```

---

## Problem Plecakowy
Moduł `knapsack.jl` implementuje strukturę i funkcje do modelowania problemu plecakowego

```@docs
KnapsackProblem
KnapsackProblem(::Int, ::T) where {T<:Real}
get_nr_of_elements(::KnapsackProblem{T}) where {T<:Real}
get_capacity(::KnapsackProblem{T}) where {T<:Real}
get_utilities(::KnapsackProblem{T}) where {T<:Real}
get_utility(::KnapsackProblem{T}, ::Int) where {T<:Real}
get_weights(::KnapsackProblem{T}) where {T<:Real}
get_weight(::KnapsackProblem{T}, ::Int) where {T<:Real}
set_capacity!(::KnapsackProblem{T}, ::T) where {T<:Real}
set_utilities!(::KnapsackProblem{T}, ::AbstractVector{T}) where {T<:Real}
set_utility!(::KnapsackProblem{T}, ::Int, ::T) where {T<:Real}
set_weights!(::KnapsackProblem{T}, ::AbstractVector{T}) where {T<:Real}
set_weight!(::KnapsackProblem{T}, ::Int, ::T) where {T<:Real}
compute_knapsack!(::KnapsackProblem{T}) where {T<:Real}
```

Przykład użycia

```julia
utils = [3, 4, 5]
weis = [2, 3, 4]
knp = KnapsackProblem{Int}(3, 5)
set_utilities!(knp, utils)
set_weights!(knp, weis)

optimal, selected = compute_knapsack!(knp)
```

---

## Problem Przepływu o Wypukłym Koszcie 
Moduł `convexCostFLow.jl` implementuje strukturę i funkcje do modelowania Problemu Przepływu o Wypukłym Koszcie 

```@docs
ConvexCostFlowProblem
ConvexCostFlowProblem(::Int) where {T<:Real}
get_problem_graph(::ConvexCostFlowProblem{T}) where {T<:Real}
get_node_demand(::ConvexCostFlowProblem{T}, node::Int) where {T<:Real}
get_nodes_demand_vector(::ConvexCostFlowProblem{T}) where {T<:Real}
get_edge_capacity_matrix(::ConvexCostFlowProblem{T}) where {T<:Real}
get_edge_cost_function(::ConvexCostFlowProblem{T}, ::Int, ::Int) where {T<:Real}
get_edge_cost_functions_matrix(::ConvexCostFlowProblem{T}) where {T<:Real}
set_node_demand!(::ConvexCostFlowProblem{T}, ::Int, ::T) where {T<:Real}
set_nodes_demands!(::ConvexCostFlowProblem{T}, ::AbstractVector{T}) where {T<:Real}
set_edge_capacity!(::ConvexCostFlowProblem{T}, ::Int, ::Int, ::T) where {T<:Real}
set_edges_capacities!(::ConvexCostFlowProblem{T}, ::AbstractMatrix{T}) where {T<:Real}
set_edge_cost_function!(::ConvexCostFlowProblem{T}, ::Int, ::Int, ::Function) where {T<:Real}
add_edge_ccf!(::ConvexCostFlowProblem{T}, ::Int, ::Int, ::T, ::Function) where {T<:Real}
get_source(::ConvexCostFlowProblem)
get_sink(::ConvexCostFlowProblem)
set_source!(::ConvexCostFlowProblem, ::Int)
set_sink!(::ConvexCostFlowProblem, ::Int)
compute_convex_cost_flow!(::ConvexCostFlowProblem{T}, ::Union{Int, Nothing}, ::Union{Int, Nothing}) where {T<:Real}
```

Przykład użycia

```julia
problem = ConvexCostFlowProblem{Float64}(3)
add_edge_ccf!(problem, 1, 2, 10.0, x -> x^2)
add_edge_ccf!(problem, 2, 3, 10.0, x -> x^2)
add_edge_ccf!(problem, 1, 3, 10.0, x -> 4*x^2)

set_source!(problem, 1)
set_sink!(problem, 3)

set_node_demand!(problem, 1, -2.0)
set_node_demand!(problem, 3, 2.0)

cost, flow = compute_convex_cost_flow!(problem)
```

---

## Problem Dynamic Lot-Sizing
Moduł `dynamicLotSizing.jl` implementuje strukturę i funkcje do modelowania Problemu Dynamic Lot-Sizing

```@docs
DynamicLotSizingProblem
get_number_of_periods(::DynamicLotSizingProblem)
get_demand(::DynamicLotSizingProblem{T}, ::Int) where {T<:Real}
get_demands(::DynamicLotSizingProblem{T}) where {T<:Real}
get_production_cost(::DynamicLotSizingProblem{T}, ::Int) where {T<:Real}
get_production_costs(::DynamicLotSizingProblem{T}) where {T<:Real}
get_inventory_cost(::DynamicLotSizingProblem{T}, ::Int) where {T<:Real}
get_inventory_costs(::DynamicLotSizingProblem{T}) where {T<:Real}
set_demand!(::DynamicLotSizingProblem{T}, ::Int, demand::T) where {T<:Real}
set_demands!(::DynamicLotSizingProblem{T}, ::Vector{T}) where {T<:Real}
set_production_cost!(::DynamicLotSizingProblem{T}, ::Int, ::T) where {T<:Real}
set_production_costs!(::DynamicLotSizingProblem{T}, ::Vector{T}) where {T<:Real}
set_inventory_cost!(::DynamicLotSizingProblem{T}, ::Int, ::T) where {T<:Real}
set_inventory_costs!(::DynamicLotSizingProblem{T}, ::Vector{T}) where {T<:Real}
set_production_capacity!(::DynamicLotSizingProblem{T}, ::Int, ::T) where {T<:Real}
set_production_capacities!(::DynamicLotSizingProblem{T}, ::Vector{T}) where {T<:Real}
set_inventory_capacity!(::DynamicLotSizingProblem{T}, ::Int, ::T) where {T<:Real}
set_inventory_capacities!(::DynamicLotSizingProblem{T}, ::Vector{T}) where {T<:Real}
compute_dynamic_lot_sizing!(problem::DynamicLotSizingProblem{T}) where {T<:Real}

```

---

## Problem Przepływu o Minimalnym Koszcie z Niezerowymi Dolnymi Ograniczeniami Przepływu

```@docs
NonzeroLowerBoundsMCFProblem
NonzeroLowerBoundsMCFProblem(::Int) where {T<:Real}
get_problem_graph(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
get_node_demand(::NonzeroLowerBoundsMCFProblem{T}, ::Int) where {T<:Real}
get_nodes_demand_vector(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
get_edge_lower_bound_matrix(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
get_edge_capacity_matrix(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
get_edge_cost_matrix(::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
set_node_demand!(::NonzeroLowerBoundsMCFProblem{T}, ::Int, ::T) where {T<:Real}
set_nodes_demands!(::NonzeroLowerBoundsMCFProblem{T}, ::AbstractVector{T}) where {T<:Real}
set_edge_lower_bound!(::NonzeroLowerBoundsMCFProblem{T}, ::Int, ::Int, ::T) where {T<:Real}
set_edges_lower_bounds!(::NonzeroLowerBoundsMCFProblem{T}, ::AbstractMatrix{T}) where {T<:Real}
set_edge_capacity!(::NonzeroLowerBoundsMCFProblem{T}, ::Int, ::Int, ::T) where {T<:Real}
set_edges_capacities!(::NonzeroLowerBoundsMCFProblem{T}, ::AbstractMatrix{T}) where {T<:Real}
set_edge_cost!(::NonzeroLowerBoundsMCFProblem{T}, ::Int, ::Int, ::T) where {T<:Real}
set_edges_costs!(::NonzeroLowerBoundsMCFProblem{T}, ::AbstractMatrix{T}) where {T<:Real}
add_edge_nzlb!(::NonzeroLowerBoundsMCFProblem{T}, ::Int, ::Int, ::T, ::T, ::T) where {T<:Real}
get_source(::NonzeroLowerBoundsMCFProblem)
get_sink(::NonzeroLowerBoundsMCFProblem)
set_source!(::NonzeroLowerBoundsMCFProblem, ::Int)
set_sink!(::NonzeroLowerBoundsMCFProblem, ::Int)
compute_nonzero_lower_bounds_mcf!(::NonzeroLowerBoundsMCFProblem{T}, ::Union{Int, Nothing}, ::Union{Int, Nothing}) where {T<:Real}

```

---