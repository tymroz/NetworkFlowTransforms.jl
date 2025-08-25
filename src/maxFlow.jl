struct MaxFlowProblem{T<:Real}
    graph::NetworkGraph{T}
    source::Int                 # source
    sink::Int                   # sink
    metadata::Dict{String, Any} # additional information
end

function MaxFlowProblem{T}(source::Int, sink::Int) where {T<:Real}
    MaxFlowProblem{T}(
        NetworkGraph{T}(),
        source,
        sink,
        Dict{String, Any}()
    )
end