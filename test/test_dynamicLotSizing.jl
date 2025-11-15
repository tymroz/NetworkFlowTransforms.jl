using NetworkFlowTransforms
using Test
using GLPK


@testset "DynamicLotSizingProblem - konstruktor i domyślne wartości" begin
	p = DynamicLotSizingProblem{Float64}(3)
	@test get_number_of_periods(p) == 3
	@test length(get_demands(p)) == 3
	@test length(get_production_costs(p)) == 3
	@test length(get_inventory_costs(p)) == 2
	@test all(d -> d == 0.0, get_demands(p))
	@test all(c -> c == 0.0, get_production_costs(p))
	@test all(h -> h == 0.0, get_inventory_costs(p))
end


@testset "DynamicLotSizingProblem - settery i gettery" begin
	p = DynamicLotSizingProblem{Float64}(4)
	set_demands!(p, [10.0, 15.0, 20.0, 12.0])
	set_production_costs!(p, [5.0, 5.5, 5.2, 5.8])
	set_inventory_costs!(p, [1.0, 1.0, 1.0])
	set_production_capacities!(p, [100.0, 100.0, 100.0, 100.0])
	set_inventory_capacities!(p, [50.0, 50.0, 50.0])

	@test get_demands(p) == [10.0, 15.0, 20.0, 12.0]
	@test get_production_costs(p) == [5.0, 5.5, 5.2, 5.8]
	@test get_inventory_costs(p) == [1.0, 1.0, 1.0]
end


@testset "DynamicLotSizingProblem - niepoprawne argumenty powinny rzucać" begin
	@test_throws ArgumentError DynamicLotSizingProblem{Float64}(0)

	p = DynamicLotSizingProblem{Float64}(3)
	@test_throws ArgumentError set_demands!(p, [1.0, 2.0])
	@test_throws ArgumentError set_production_costs!(p, [1.0, 2.0])
	@test_throws ArgumentError set_inventory_costs!(p, [1.0, 2.0, 3.0])
	@test_throws ArgumentError set_production_capacities!(p, [1.0, -2.0, 3.0])
	@test_throws ArgumentError set_inventory_capacities!(p, [1.0, -5.0])
end


@testset "compute_dynamic_lot_sizing! - brak przenoszenia (wysoki koszt magazynowania)" begin
	p = DynamicLotSizingProblem{Float64}(2)
	set_demands!(p, [10.0, 5.0])
	set_production_costs!(p, [1.0, 2.0])
	set_inventory_costs!(p, [1000.0])

	cost, prod, inv = compute_dynamic_lot_sizing!(p)
	@test all(isapprox.(prod, [10.0, 5.0], atol=1e-8))
	@test length(inv) == 1
	@test all(isapprox.(inv, [0.0], atol=1e-8))
	@test isapprox(cost, 1.0*10.0 + 2.0*5.0, atol=1e-8)
end


@testset "compute_dynamic_lot_sizing! - przenoszenie gdy koszt magazynowania zerowy" begin
	p = DynamicLotSizingProblem{Float64}(2)
	set_demands!(p, [10.0, 5.0])
	set_production_costs!(p, [1.0, 3.0])
	set_inventory_costs!(p, [0.0])

	cost, prod, inv = compute_dynamic_lot_sizing!(p)
	@test all(isapprox.(prod, [15.0, 0.0], atol=1e-8))
	@test length(inv) == 1
	@test all(isapprox.(inv, [5.0], atol=1e-8))
	@test isapprox(cost, 1.0*15.0 + 0.0*5.0, atol=1e-8)
end


@testset "compute_dynamic_lot_sizing! - przypadek funkcjonalny (produkcja na zapas)" begin
	p = DynamicLotSizingProblem{Float64}(3)
	set_demands!(p, [5.0, 0.0, 5.0])
	set_production_costs!(p, [1.0, 3.0, 2.0])
	set_inventory_costs!(p, [0.1, 0.1])

	cost, prod, inv = compute_dynamic_lot_sizing!(p)

	@test all(isapprox.(prod, [10.0, 0.0, 0.0], atol=1e-8))
	@test length(inv) == 2
	@test all(isapprox.(inv, [5.0, 5.0], atol=1e-8))
	@test isapprox(cost, 11.0, atol=1e-8)
end
