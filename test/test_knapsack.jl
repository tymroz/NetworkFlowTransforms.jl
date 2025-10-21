using NetworkFlowTransforms
using Test

@testset "prosty problem" begin
    n = 3
    cap = 5
    utils = [3, 4, 5]
    weis = [2, 3, 4]
    knp = KnapsackProblem{Int}(n, cap)
    set_utilities!(knp, utils)
    set_weights!(knp, weis)

    optimal, selected = compute_knapsack!(knp)
    @test optimal == 7
    @test selected == [1,2]
end

@testset "reczne ustawianie kosztow" begin
    n = 3
    cap = 5
    utils = [3, 4, 5]
    weis = [2, 3, 4]
    knp = KnapsackProblem{Int}(n, cap)
    set_utility!(knp, 1, 3)
    set_utility!(knp, 2, 4)
    set_utility!(knp, 3, 5)
    set_weight!(knp, 1, 2)
    set_weight!(knp, 2, 3)
    set_weight!(knp, 3, 4)

    optimal, selected = compute_knapsack!(knp)
    @test optimal == 7
    @test selected == [1,2]
end