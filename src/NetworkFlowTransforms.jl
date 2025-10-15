module NetworkFlowTransforms

export NetworkGraph, NetworkEdge, add_node!, add_edge!, remove_edge!, outgoing_edges, incoming_edges, print_edges_with_flow
export MaxFlowProblem, get_max_flow, compute_max_flow!
export MinCostFlowProblem, get_min_cost, compute_min_cost_flow!, set_demand!, get_demand
export ShortestPathProblem, get_distance, compute_shortest_path!
export AssignmentProblem, set_cost!, compute_assignment!, get_assignments, get_total_cost
export BipartieMatchingProblem, add_node_to_left!, add_node_to_right!, add_edge_between_partitions!, compute_matching!, get_matching, get_max_matching_size
export MaxWeightClosureProblem, set_weight!, get_weight, compute_max_weight_closure!, get_max_closure, get_max_closure_weight, get_sum_of_all_positive_weights
export maxFlow_to_minCostFlow, shortestPath_to_minCostFlow, assignment_to_minCostFlow, bipartieMatching_to_maxFlow, maximumWeightClosure_to_maxFlow

include("networkGraph.jl")
include("maxFlow.jl")
include("minCostFlow.jl")
include("shortestPath.jl")
include("assignment.jl")
include("bipartieMatching.jl")
include("maximumWeightClosure.jl")
include("transformations.jl")

end # module NetworkFlowTransforms
