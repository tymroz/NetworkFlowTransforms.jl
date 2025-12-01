module NetworkFlowTransforms


export MaxFlowProblem, compute_max_flow!, add_edge_mf!, get_problem_graph, get_capacity_matrix, set_edge_capacity!, set_edges_capacities!, get_source, get_sink, set_source!, set_sink!
export MinCostFlowProblem, get_problem_graph, get_node_demand, get_nodes_demand_vector, get_edge_capacity_matrix, get_edge_cost_matrix, set_node_demand!, set_nodes_demands!, set_edge_capacity!, set_edges_capacities!, set_edge_cost!, set_edges_costs!, add_edge_mcf!, compute_min_cost_flow!, get_source, get_sink, set_source!, set_sink!
export ShortestPathProblem, get_problem_graph, get_weights_matrix, get_edge_weight, set_edge_weight!, set_edges_weights!, add_edge_sp!, get_source, get_target, set_source!, set_target!, compute_shortest_path!, compute_longest_path!
export AssignmentProblem, get_cost_matrix, get_cost, get_nr_of_elements_in_each_partition, set_cost!, compute_min_cost_assignment!
export BipartiteCardinalityMatchingProblem, add_edge_between_partitions!, get_problem_graph, compute_matching!
export MaximumWeightClosureProblem, get_problem_graph, get_weight, get_nodes_weights, get_sum_of_all_positive_weights, set_weight!, set_nodes_weights!, add_edge_mwc!, compute_max_weight_closure!
export KnapsackProblem, get_nr_of_elements, get_capacity, get_utilities, get_utility, get_weights, get_weight, set_capacity!, set_utilities!, set_utility!, set_weights!, set_weight!, compute_knapsack!
export ConvexCostFlowProblem, get_problem_graph, get_node_demand, get_nodes_demand_vector, get_edge_capacity_matrix, get_edge_capacity, get_edge_cost_function, get_edge_cost_functions_matrix, set_node_demand!, set_nodes_demands!, set_edge_capacity!, set_edges_capacities!, set_edge_cost_function!, add_edge_ccf!, compute_convex_cost_flow!, get_source, get_sink, set_source!, set_sink!
export DynamicLotSizingProblem, get_number_of_periods, get_demand, get_demands, get_production_cost, get_production_costs, get_inventory_cost, get_inventory_costs, set_demand!, set_demands!, set_production_cost!, set_production_costs!, set_inventory_cost!, set_inventory_costs!, set_production_capacity!, set_production_capacities!, set_inventory_capacity!, set_inventory_capacities!, compute_dynamic_lot_sizing!
export NonzeroLowerBoundsMCFProblem, get_problem_graph, get_node_demand, get_nodes_demand_vector, get_edge_lower_bound_matrix, get_edge_capacity_matrix, get_edge_cost_matrix, set_node_demand!, set_nodes_demands!, set_edge_capacity!, set_edges_capacities!, set_edge_lower_bound!, set_edges_lower_bounds!, set_edge_cost!, set_edges_costs!, add_edge_nzlb!, compute_nonzero_lower_bounds_mcf!, get_source, get_sink, set_source!, set_sink!
export maxFlow_to_minCostFlow, shortestPath_to_minCostFlow, assignment_to_minCostFlow, bipartiteMatching_to_maxFlow, maximumWeightClosure_to_maxFlow, shortestPath_to_assignment, knapsack_to_shortestPath, convexCostFlow_to_minCostFlow, dynamicLotSizing_to_minCostFlow, nonzeroLowerBoundsMCF_to_minCostFlow


include("maxFlow.jl")
include("minCostFlow.jl")
include("shortestPath.jl")
include("assignment.jl")
include("bipartiteMatching.jl")
include("maximumWeightClosure.jl")
include("knapsack.jl")
include("convexCostFlow.jl")
include("dynamicLotSizing.jl")
include("nonZeroLowerBoundsMCF.jl")
include("transformations.jl")


end # module NetworkFlowTransforms
