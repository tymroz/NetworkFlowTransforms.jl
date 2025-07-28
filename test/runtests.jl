using NetworkFlowTransforms
using Test

@testset "NetworkFlowTransforms Tests" begin
    @testset "Greet Function" begin
        include("test_greet.jl")
    end

    @testset "Basic Arithmetic" begin
        include("test_arithmetic.jl")
    end
end