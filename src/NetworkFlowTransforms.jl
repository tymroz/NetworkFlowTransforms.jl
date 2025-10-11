module NetworkFlowTransforms

export NetworkGraph, NetworkEdge, add_node!, add_edge!, remove_edge!, outgoing_edges, incoming_edges
export MaxFlowProblem, get_max_flow, compute_max_flow!
export MinCostFlowProblem, get_min_cost, compute_min_cost_flow!, set_demand!, get_demand
export ShortestPathProblem, get_distance, compute_shortest_path!
export AssignmentProblem, set_cost!, compute_assignment!, get_assignments, get_total_cost
export maxFlow_to_minCostFlow, shortestPath_to_minCostFlow, assignment_to_minCostFlow

include("networkGraph.jl")
include("maxFlow.jl")
include("minCostFlow.jl")
include("shortestPath.jl")
include("assignment.jl")
include("transformations.jl")

end # module NetworkFlowTransforms
