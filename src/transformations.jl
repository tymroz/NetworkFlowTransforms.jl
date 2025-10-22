"""
    maxFlow_to_minCostFlow(maxFlow_problem::MaxFlowProblem{T}) where {T<:Real}

Transformacja problemu maksymalnego przepływu do równoważnego problemu przepływu o minimalnym koszcie.

# Opis
Tworzy instancję `MinCostFlowProblem{T}` wykorzystując tę samą strukturę grafu i macierz przepustowości
zadanego `MaxFlowProblem`. Dodatkowo wstawia krawędź z węzła ujściowego do źródła o bardzo dużej przepustowości
oraz ujemnym koszcie, aby wymusić przesył możliwie maksymalnej ilości przepływu w rozwiązaniu MCF.

# Argumenty
- `maxFlow_problem::MaxFlowProblem{T}` - problem maksymalnego przepływu do przekształcenia

# Zwraca
- `MinCostFlowProblem{T}` - utworzony problem przepływu o minimalnym koszcie odpowiadający oryginalnemu problemowi maksymalnego przepływu

# Przykład
```julia
mf = MaxFlowProblem{Float64}(4)
add_edge_mf!(mf, 1, 2, 10.0)
add_edge_mf!(mf, 1, 3, 10.0)
add_edge_mf!(mf, 2, 4, 10.0)
add_edge_mf!(mf, 3, 4, 10.0)
set_source!(mf, 1)
set_sink!(mf, 4)

mcf = maxFlow_to_minCostFlow(mf)
cost, flow = compute_min_cost_flow!(mcf)
```
"""
function maxFlow_to_minCostFlow(maxFlow_problem::MaxFlowProblem{T}) where {T<:Real}
    mcf = MinCostFlowProblem{T}(
        maxFlow_problem.graph,
        zeros(T, nv(maxFlow_problem.graph)),
        get_capacity_matrix(maxFlow_problem),
        spzeros(T, nv(maxFlow_problem.graph), nv(maxFlow_problem.graph))
    )
    
    add_edge_mcf!(mcf, maxFlow_problem.sink, maxFlow_problem.source, typemax(T), T(-1))

    return mcf
end


"""
    shortestPath_to_minCostFlow(sp_problem::ShortestPathProblem{T}) where {T<:Real}

Transformacja najkrótszej ścieżki do równoważnego problemu przepływu o minimalnym koszcie.

# Opis
Tworzy instancję `MinCostFlowProblem{T}` wykorzystując tę samą strukturę grafu i macierz kosztów
zadanego `ShortestPathProblem`.

# Argumenty
- `sp_problem::ShortestPathProblem{T}` - problem najkrótszej ścieżki do przekształcenia

# Zwraca
- `MinCostFlowProblem{T}` - utworzony problem przepływu o minimalnym koszcie odpowiadający oryginalnemu problemowi najkrótszej ścieżki

# Przykład
```julia
sp = ShortestPathProblem{Float64}(4)
add_edge_sp!(sp, 1, 2, 10.0)
add_edge_sp!(sp, 1, 3, 10.0)
add_edge_sp!(sp, 2, 4, 10.0)
add_edge_sp!(sp, 3, 4, 10.0)
set_source!(sp, 1)
set_target!(sp, 4)

mcf = shortestPath_to_minCostFlow(sp)
cost, flow = compute_min_cost_flow!(mcf)
```
"""
function shortestPath_to_minCostFlow(sp_problem::ShortestPathProblem{T}) where {T<:Real}
    mcf = MinCostFlowProblem{T}(
        sp_problem.graph,
        zeros(T, nv(sp_problem.graph)),
        spzeros(T, nv(sp_problem.graph), nv(sp_problem.graph)),
        get_weights_matrix(sp_problem)
    )
    
    set_node_demand!(mcf, sp_problem.source, T(-1))
    set_node_demand!(mcf, sp_problem.target, T(1))

    for e in edges(sp_problem.graph)
        set_edge_capacity!(mcf, e.src, e.dst, T(1))
    end

    return mcf
end


"""
    assignment_to_minCostFlow(assignment_problem::AssignmentProblem{T}) where {T<:Real}

Transformacja dopasowania o minimalnym koszcie do równoważnego problemu przepływu o minimalnym koszcie.

# Opis
Tworzy instancję `MinCostFlowProblem{T}` wykorzystując macierz kosztów zadanego `AssignmentProblem`.

# Argumenty
- `assignment_problem::AssignmentProblem{T}` - problem dopasowania o minimalnym koszcie do przekształcenia

# Zwraca
- `MinCostFlowProblem{T}` - utworzony problem przepływu o minimalnym koszcie odpowiadający oryginalnemu problemowi dopasowania o minimanlnym koszcie

# Przykład
```julia
cost_matrix = [77  51  42;
               72   4  47;
               24  50  77]
asg = AssignmentProblem{Int}(cost_matrix)

mcf = assignment_to_minCostFlow(asg)
cost, flow = compute_min_cost_flow!(mcf)
```
"""
function assignment_to_minCostFlow(assignment_problem::AssignmentProblem{T}) where {T<:Real}
    nr_el = get_nr_of_elements_in_each_partition(assignment_problem)

    mcf = MinCostFlowProblem{T}(nr_el + nr_el)

    for i in 1:nr_el
        for j in 1:nr_el
            cost = get_cost(assignment_problem, i, j)
            if cost != 0
                add_edge_mcf!(mcf, i, j + nr_el, T(1), cost)
            end
        end
    end

    for i in 1:nr_el
        set_node_demand!(mcf, i, T(-1))
    end

    for j in 1:nr_el
        set_node_demand!(mcf, j + nr_el, T(1))
    end

    set_source!(mcf, 1)
    set_sink!(mcf, nr_el + nr_el)

    return mcf
end


"""
    bipartiteMatching_to_maxFlow(bp_problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}

Transformacja maksymalnego skojarzenia w grafie dwudzielnym do równoważnego problemu maksymalnego przepływu.

# Opis
Tworzy instancję `MaxFlowProblem{T}` wykorzystując graf zadanego `BipartiteCardinalityMatchingProblem`.

# Argumenty
- `bp_problem::BipartiteCardinalityMatchingProblem{T}` - problem maksymalnego skojarzenia w grafie dwudzielnym do przekształcenia

# Zwraca
- `MaxFlowProblem{T}` - utworzony problem maksymalnego przepływu odpowiadający oryginalnemu problemowi maksymalnego skojarzenia w grafie dwudzielnym

# Przykład
```julia
bp = BipartiteCardinalityMatchingProblem{Int}(DiGraph(7))
add_edge_between_partitions!(bp, 1, 4)
add_edge_between_partitions!(bp, 2, 5)
add_edge_between_partitions!(bp, 1, 5)
add_edge_between_partitions!(bp, 2, 7)
add_edge_between_partitions!(bp, 3, 6)

mf = bipartiteMatching_to_maxFlow(bp)
flow, flow_matrix = compute_max_flow!(mf)
```
"""
function bipartiteMatching_to_maxFlow(bp_problem::BipartiteCardinalityMatchingProblem{T}) where {T<:Real}
    graph = bp_problem.graph
    map = bipartite_map(graph)
    left = findall(x -> x == 1, map)
    right = findall(x -> x == 2, map)

    mf = MaxFlowProblem{T}(nv(graph) + 2)
    source = nv(graph) + 1
    sink = nv(graph) + 2
    set_source!(mf, source)
    set_sink!(mf, sink)
    for u in left
        add_edge_mf!(mf, source, u, T(1))
    end
    for v in right
        add_edge_mf!(mf, v, sink, T(1))
    end
    for e in edges(graph)
        add_edge_mf!(mf, src(e), dst(e), T(1))
    end

    return mf
end


"""
    maximumWeightClosure_to_maxFlow(mwc_problem::MaximumWeightClosureProblem{T}) where {T<:Real}

Transformacja zamknięcia o maksymalnej wadze do równoważnego problemu maksymalnego przepływu.

# Opis
Tworzy instancję `MaxFlowProblem{T}` wykorzystując graf i wagi zadanego `MaximumWeightClosureProblem`.

# Argumenty
- `mwc_problem::MaximumWeightClosureProblem{T}` - problem zamknięcia o maksymalnej wadze do przekształcenia

# Zwraca
- `MaxFlowProblem{T}` - utworzony problem maksymalnego przepływu odpowiadający oryginalnemu problemowi zamknięcia o maksymalnej wadze

# Uwaga
Należy pamiętać, że po transformacji i wyznaczeniu maksymalnego przepływu dla nowego problemu `MaxFLowProblem` wartość maksymalnego przepływu nie jest równa wadze maksymalnego domknięcia. Wtedy zachodzi równość `waga_maks_zamkniecia == suma_dodatnich_wag_MCW - maksymalny_przepływ` 

# Przykład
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

mf = maximumWeightClosure_to_maxFlow(mwc)
flow, flow_matrix = compute_max_flow!(mf)
waga_maks_zamkniecia = get_sum_of_all_positive_weights(mwc) - flow
```
"""
function maximumWeightClosure_to_maxFlow(mwc_problem::MaximumWeightClosureProblem{T}) where {T<:Real}
    graph = get_problem_graph(mwc_problem)
    weights = get_nodes_weights(mwc_problem)

    mf = MaxFlowProblem{T}(nv(graph) + 2)
    source = nv(graph) + 1
    sink = nv(graph) + 2
    set_source!(mf, source)
    set_sink!(mf, sink)

    for node in 1:nv(graph)
        weight = get_weight(mwc_problem, node)
        if weight > 0
            add_edge_mf!(mf, source, node, weight)
        elseif weight < 0
            add_edge_mf!(mf, node, sink, -weight)
        end
    end

    for e in edges(graph)
        add_edge_mf!(mf, src(e), dst(e), typemax(T))
    end

    return mf
end


"""
    shortestPath_to_assignment(sp_problem::ShortestPathProblem{T}) where {T<:Real}

Transformacja najkrótszej ścieżki do równoważnego problemu dopasowania o minimalnym koszcie.

# Opis
Tworzy instancję `AssignmentProblem{T}` wykorzystując tę samą strukturę grafu i macierz kosztów
zadanego `ShortestPathProblem`.

# Argumenty
- `sp_problem::ShortestPathProblem{T}` - problem najkrótszej ścieżki do przekształcenia

# Zwraca
- `AssignmentProblem{T}` - utworzony problem dopasowania o najmniejszym koszcie odpowiadający oryginalnemu problemowi najkrótszej ścieżki

# Przykład
```julia
sp = ShortestPathProblem{Int}(4)
add_edge_sp!(sp, 1, 2, 1)
add_edge_sp!(sp, 2, 4, 5)
add_edge_sp!(sp, 1, 3, 2)
add_edge_sp!(sp, 3, 4, 1)

asg = shortestPath_to_assignment(sp)
pairs = compute_min_cost_assignment!(asg)
```
"""
function shortestPath_to_assignment(sp_problem::ShortestPathProblem{T}) where {T<:Real}
    graph = get_problem_graph(sp_problem)
    source = get_source(sp_problem)
    target = get_target(sp_problem)
    n = nv(graph) - 1
    inf_value = sum(abs(get_edge_weight(sp_problem, src(e), dst(e))) for e in edges(graph)) + T(1)
    asg = AssignmentProblem{T}(n)

    for i in 1:n, j in 1:n
        set_cost!(asg, i, j, inf_value)
    end

    for i in 1:(source-1)
        set_cost!(asg, i, i, zero(T))
    end

    for i in (source+1):n
        set_cost!(asg, i, i-1, zero(T))
    end

    if target <= n
        for i in target:n
            set_cost!(asg, i, i, zero(T))
        end
    end

    for e in edges(graph)
        s, d = src(e), dst(e)
        if s != target && d != source
            set_cost!(asg, s, d-1, get_edge_weight(sp_problem, s, d))
        end
    end

    return asg
end


"""
    knapsack_to_shortestPath(knp_problem::KnapsackProblem{T}) where {T<:Real}

Transformacja problemu plecakowego do równoważnego problemu najkrótszej ścieżki.

# Opis
Tworzy instancję `ShortestPathProblem{T}` wykorzystując pojemność plecaka, wektory wag i użyteczności
zadanego `KnapsackProblem`.

# Argumenty
- `knp_problem::KnapsackProblem{T}` - problem plecakowy do przekształcenia

# Zwraca
- `ShortestPathProblem{T}` - utworzony problem najkrótszej ścieżki odpowiadający oryginalnemu problemowi plecakowemu

# Przykład
```julia
utils = [40, 15, 20, 10]
weis = [4, 2, 3, 1]
knp = KnapsackProblem{Int}(4, 6)
set_utilities!(knp, utils)
set_weights!(knp, weis)

sp = knapsack_to_shortestPath(knp)    
dist = compute_shortest_path!(sp, true)
```
"""
function knapsack_to_shortestPath(knp_problem::KnapsackProblem{T}) where {T<:Real}
    n = get_nr_of_elements(knp_problem)
    cap = get_capacity(knp_problem)
    utilities = get_utilities(knp_problem)
    weights = get_weights(knp_problem)
    
    graph_size = (cap + 1) * n + 2
    source = graph_size - 1
    target = graph_size
    sp = ShortestPathProblem{T}(graph_size)
    set_source!(sp, source)
    set_target!(sp, target)
    
    add_edge_sp!(sp, source, 1, zero(T))
    add_edge_sp!(sp, source, n * weights[1] + 1, -utilities[1])
    
    node_index(item, capacity_used) = item + capacity_used * n
    
    for capacity_used in 0:cap
        add_edge_sp!(sp, node_index(n, capacity_used), target, zero(T))
        
        for item in 1:(n-1)
            add_edge_sp!(sp, node_index(item, capacity_used), node_index(item + 1, capacity_used), zero(T))
        end
        
        if capacity_used < cap
            for item in 1:(n-1)
                new_capacity = capacity_used + weights[item + 1]
                if new_capacity <= cap
                    add_edge_sp!(sp, node_index(item, capacity_used), node_index(item + 1, new_capacity), -utilities[item + 1])
                end
            end
        end
    end
    
    return sp
end


# TODO
#ConvexFLOW to MCF
#DYNAMIClotSIZING to MCF/SP, 
#JUSTINTIME to MCF/SP, 
#TransformationProblem to MCF/SP