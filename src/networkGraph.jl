mutable struct NetworkEdge{T<:Real}
    from::Int                    # source node
    to::Int                      # target node
    capacity::T                  # capacity
    cost::T                      # unit cost (for min cost flow)
    flow::T                      # current flow
    id::Int                      # unique edge identifier
end

mutable struct NetworkGraph{T<:Real}
    nodes::Vector{Int}                          # list of nodes
    edges::Vector{NetworkEdge{T}}               # list of edges
    adjacency_list::Dict{Int, Vector{Int}}      # adjacency list (edge indices)
    reverse_adjacency::Dict{Int, Vector{Int}}   # incoming edges for each node
    node_count::Int
    edge_count::Int
end

function NetworkGraph{T}() where {T<:Real}
    NetworkGraph{T}(
        Int[],
        NetworkEdge{T}[],
        Dict{Int, Vector{Int}}(),
        Dict{Int, Vector{Int}}(),
        0,
        0
    )
end


function add_node!(graph::NetworkGraph{T}, node_id::Int) where {T<:Real}
    if !(node_id in graph.nodes)
        push!(graph.nodes, node_id)
        graph.adjacency_list[node_id] = Int[]
        graph.reverse_adjacency[node_id] = Int[]
        graph.node_count += 1
    end
    return graph
end

function add_edge!(graph::NetworkGraph{T}, from::Int, to::Int, capacity::T, cost::T = zero(T), flow::T = zero(T)) where {T<:Real}
    add_node!(graph, from)
    add_node!(graph, to)
    
    edge_id = length(graph.edges) + 1
    edge = NetworkEdge(from, to, capacity, cost, flow, edge_id)
    push!(graph.edges, edge)
    
    push!(graph.adjacency_list[from], edge_id)
    push!(graph.reverse_adjacency[to], edge_id)
    
    graph.edge_count += 1
    return edge_id
end

function remove_edge!(graph::NetworkGraph{T}, edge_id::Int) where {T<:Real}
    if edge_id > length(graph.edges) || edge_id <= 0
        throw(BoundsError("Invalid edge ID: $edge_id"))
    end
    
    edge = graph.edges[edge_id]
    
    filter!(id -> id != edge_id, graph.adjacency_list[edge.from])
    filter!(id -> id != edge_id, graph.reverse_adjacency[edge.to])
end

function outgoing_edges(graph::NetworkGraph{T}, node::Int) where {T<:Real}
    if haskey(graph.adjacency_list, node)
        return [graph.edges[id] for id in graph.adjacency_list[node]]
    else
        return NetworkEdge{T}[]
    end
end

function incoming_edges(graph::NetworkGraph{T}, node::Int) where {T<:Real}
    if haskey(graph.reverse_adjacency, node)
        return [graph.edges[id] for id in graph.reverse_adjacency[node]]
    else
        return NetworkEdge{T}[]
    end
end

function print_edges_with_flow(graph::NetworkGraph{T}) where {T<:Real}
    for edge in graph.edges
        println("Edge $(edge.id): from $(edge.from) to $(edge.to), capacity=$(edge.capacity), cost=$(edge.cost), flow=$(edge.flow)")
    end
end