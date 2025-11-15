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

Transformacja przydziału do równoważnego problemu przepływu o minimalnym koszcie.

# Opis
Tworzy instancję `MinCostFlowProblem{T}` wykorzystując macierz kosztów zadanego `AssignmentProblem`.

# Argumenty
- `assignment_problem::AssignmentProblem{T}` - problem przydziału do przekształcenia

# Zwraca
- `MinCostFlowProblem{T}` - utworzony problem przepływu o minimalnym koszcie odpowiadający oryginalnemu problemowi przydziału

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

Transformacja domknięcia o maksymalnej wadze do równoważnego problemu maksymalnego przepływu.

# Opis
Tworzy instancję `MaxFlowProblem{T}` wykorzystując graf i wagi zadanego `MaximumWeightClosureProblem`.

# Argumenty
- `mwc_problem::MaximumWeightClosureProblem{T}` - problem domknięcia o maksymalnej wadze do przekształcenia

# Zwraca
- `MaxFlowProblem{T}` - utworzony problem maksymalnego przepływu odpowiadający oryginalnemu problemowi domknięcia o maksymalnej wadze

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


"""
    convexCostFlow_to_minCostFlow(ccf_problem::ConvexCostFlowProblem{T}) where {T<:Real}

Transformacja problemu przepływu o koszcie wypukłym do równoważnego problemu przepływu o minimalnym koszcie.

# Opis
Tworzy instancję `MinCostFlowProblem{T}` wykorzystując strukturę grafu, pojemności krawędzi, funkcje kosztu na krawędziach, wektor popytu/podaży 
zadanego `ConvexCostFlowProblem`.

# Argumenty
- `ccf_problem::ConvexCostFlowProblem{T}` - problem przepływu o koszcie wypukłym do przekształcenia

# Zwraca
- `MinCostFlowProblem{T}` - utworzony problem przepływu o minimalnym koszcie odpowiadający oryginalnemu problemowi przepływu o koszcie wypukłym 

# Przykład
```julia
problem = ConvexCostFlowProblem{Float64}(3)
    
add_edge_ccf!(problem, 1, 2, 10.0, x -> x^2)
add_edge_ccf!(problem, 2, 3, 10.0, x -> x^2)
add_edge_ccf!(problem, 1, 3, 10.0, x -> 4*x^2)

set_source!(problem, 1)
set_sink!(problem, 3)

set_node_demand!(problem, 1, -2.0)
set_node_demand!(problem, 3, 2.0)

mcf = convexCostFlow_to_minCostFlow(problem)
mcf_cost, mcf_flow = compute_min_cost_flow!(mcf)
```
"""
function convexCostFlow_to_minCostFlow(ccf_problem::ConvexCostFlowProblem{T}) where {T<:Real}
    graph = get_problem_graph(ccf_problem)
    n = nv(graph)

    cap_mat = get_edge_capacity_matrix(ccf_problem)
    demand = get_nodes_demand_vector(ccf_problem)

    total_extra_nodes = 0
    segments_per_edge = Dict{Tuple{Int,Int}, Vector{Tuple{Int,Float64}}}() 

    for e in edges(graph)
        i = src(e); j = dst(e)
        cap = cap_mat[i, j]

        if cap <= zero(T)
            continue
        end

        capf = Float64(cap)
        cap_round = round(capf)
        cap_int = Int(cap_round)

        f = get_edge_cost_function(ccf_problem, i, j)

        if f === nothing
            segments_per_edge[(i,j)] = [ (cap_int, 0.0) ]
            continue
        end

        segs = Vector{Tuple{Int,Float64}}()
        prev_x = 0.0
        prev_delta = -typemax(T)

        for k in 1:cap_int
            x = Float64(k)
            delta_f = Float64(f(x)) - Float64(f(prev_x))
            if k > 1 && delta_f + 1e-12 < prev_delta
                throw(ArgumentError("Funkcja kosztu na krawędzi ($i,$j) nie ma niemalejących kosztów krańcowych (nie-wypukła / nie-monotoniczna)."))
            end
            push!(segs, (1, delta_f))
            prev_x = x
            prev_delta = delta_f
        end

        segments_per_edge[(i,j)] = segs
        total_extra_nodes += length(segs)
    end

    mcf = MinCostFlowProblem{T}(n + total_extra_nodes)

    new_demands = vcat(collect(demand), zeros(T, total_extra_nodes))
    set_nodes_demands!(mcf, new_demands)

    next_node = n
    for ((i,j), segs) in segments_per_edge
        if length(segs) == 1 && segs[1][2] == 0.0 && segs[1][1] != 1
            cap_units = segs[1][1]
            add_edge_mcf!(mcf, i, j, T(cap_units), zero(T))
            continue
        end

        for (unit, delta_cost) in segs
            if unit != 1
                add_edge_mcf!(mcf, i, j, T(unit), T(delta_cost / unit))
                continue
            end

            next_node += 1
            add_edge_mcf!(mcf, i, next_node, one(T), T(delta_cost))
            add_edge_mcf!(mcf, next_node, j, one(T), zero(T))
        end
    end

    set_source!(mcf, get_source(ccf_problem))
    set_sink!(mcf, get_sink(ccf_problem))

    return mcf
end



"""
    dynamicLotSizing_to_minCostFlow(dls_problem::DynamicLotSizingProblem{T}) where {T<:Real}

Transformuje problem dynamic lot-sizing na problem minimum cost flow.

Tworzy sieć przepływową z:
- Węzeł 0 (indeks 1 w grafie): źródło produkcji
- Węzły 1..K (indeksy 2..(K+1) w grafie): okresy planowania
- Łuki produkcyjne (0, j) dla j=1..K z kosztem cⱼ i przepustowością
- Łuki magazynowe (j, j+1) dla j=1..K-1 z kosztem hⱼ i przepustowością

# Argumenty
- `dls_problem::DynamicLotSizingProblem{T}` - problem dynamic lot-sizing do transformacji

# Zwraca
- `MinCostFlowProblem{T}` - odpowiadający problem minimum cost flow

# Przykład
```julia
dls = DynamicLotSizingProblem{Float64}(5)
set_demands!(dls, [10.0, 15.0, 20.0, 12.0, 8.0])
set_production_costs!(dls, [5.0, 5.5, 5.2, 5.8, 5.3])
set_inventory_costs!(dls, [1.0, 1.0, 1.0, 1.0])

mcf = dynamicLotSizing_to_minCostFlow(dls)
cost, flow = compute_min_cost_flow!(mcf, 1, nothing)
```
"""
function dynamicLotSizing_to_minCostFlow(dls_problem::DynamicLotSizingProblem{T}) where {T<:Real}
    K = dls_problem.K
    n = K + 1
    
    graph = DiGraph(n)
    
    node_demand = zeros(T, n)
    node_demand[1] = -sum(dls_problem.demand)
    for j in 1:K
        node_demand[j + 1] = dls_problem.demand[j] 
    end

    edge_capacity = spzeros(T, n, n)
    edge_cost = spzeros(T, n, n)

    for j in 1:K
        add_edge!(graph, 1, j + 1)
        edge_capacity[1, j + 1] = dls_problem.production_capacity[j]
        edge_cost[1, j + 1] = dls_problem.production_cost[j]
    end
    
    for j in 1:(K - 1)
        add_edge!(graph, j + 1, j + 2)
        edge_capacity[j + 1, j + 2] = dls_problem.inventory_capacity[j]
        edge_cost[j + 1, j + 2] = dls_problem.inventory_cost[j]
    end
    
    mcf_problem = MinCostFlowProblem{T}(graph, node_demand, edge_capacity, edge_cost)
    
    set_source!(mcf_problem, 1)
    set_sink!(mcf_problem, n)
    
    return mcf_problem
end


"""
    nonzeroLowerBoundsMCF_to_minCostFlow(nzlb_problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}

Transformuje problem MCF z niezerowymi dolnymi ograniczeniami na standardowy problem minimum cost flow.

# Argumenty
- `nzlb_problem::NonzeroLowerBoundsMCFProblem{T}` - problem z niezerowymi dolnymi ograniczeniami

# Zwraca
- `mcf_problem::MinCostFlowProblem{T}` - przekształcony standardowy problem MCF

# Przykład
```julia
nzlb = NonzeroLowerBoundsMCFProblem{Float64}(5)
add_edge_nzlb!(nzlb, 1, 2, 5.0, 15.0, 3.0)
set_node_demand!(nzlb, 1, -20.0)
set_node_demand!(nzlb, 5, 20.0)
set_source!(nzlb, 1)
set_sink!(nzlb, 5)

mcf, base_cost = nonzeroLowerBoundsMCF_to_minCostFlow(nzlb)
flow_cost, flow = compute_min_cost_flow!(mcf)
total_cost = flow_cost
```
"""
function nonzeroLowerBoundsMCF_to_minCostFlow(nzlb_problem::NonzeroLowerBoundsMCFProblem{T}) where {T<:Real}
    n = nv(nzlb_problem.graph)
    
    new_graph = DiGraph(n)
    for edge in edges(nzlb_problem.graph)
        add_edge!(new_graph, src(edge), dst(edge))
    end
    
    new_node_demand = copy(nzlb_problem.node_demand)
    
    new_edge_capacity = spzeros(T, n, n)
    new_edge_cost = spzeros(T, n, n)
    
    for edge in edges(nzlb_problem.graph)
        i = src(edge)
        j = dst(edge)
        
        lower = nzlb_problem.edge_lower_bound[i, j]
        upper = nzlb_problem.edge_capacity[i, j]
        cost = nzlb_problem.edge_cost[i, j]
        
        new_edge_capacity[i, j] = upper - lower
        
        new_edge_cost[i, j] = cost
        
        new_node_demand[i] -= lower
        new_node_demand[j] += lower
    end
    
    mcf_problem = MinCostFlowProblem{T}(new_graph, new_node_demand, new_edge_capacity, new_edge_cost)

    mcf_problem.source = nzlb_problem.source
    mcf_problem.sink = nzlb_problem.sink
    
    return mcf_problem
end
