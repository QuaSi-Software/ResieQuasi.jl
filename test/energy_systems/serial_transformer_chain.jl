using Debugger
using Test
using ResieQuasi
using ResieQuasi.EnergySystems
using ResieQuasi.Profiles

include("../test_util.jl")
include("../serial_transformer_chain_config.jl")

function test_serial_transformer_chain_with_limitations(hp_names, demand_power, expected_heat_out; with_buses=false)
    components_config = get_energy_system_serial_transformer_chain(hp_names, demand_power; with_buses=with_buses)
    simulation_parameters = get_default_sim_params()
    components = ResieQuasi.load_components(components_config, simulation_parameters)
    ooo = ResieQuasi.calculate_order_of_operations(components)
    setup_mock_run!(components, simulation_parameters; ooo=Any[ooo...])

    try
        # Run the calculated OoO. Manually prescribing the operations here
        # would not detect a change in energy results caused by the UACs.
        EnergySystems.perform_operations(components, ooo, simulation_parameters)

        # The model is lossless with a COP of 3 for all three heat pumps.
        # The fixed sink accounts for any unfulfilled demand at the last interface.
        unmet_demand = demand_power * 0.25 - expected_heat_out[3]
        for (i, hp_name) in enumerate(hp_names)
            heat_pump = components[hp_name]
            heat_in = heat_pump.input_interfaces[heat_pump.m_heat_in]
            el_in = heat_pump.input_interfaces[heat_pump.m_el_in]
            heat_out = heat_pump.output_interfaces[heat_pump.m_heat_out]
            expected_heat_in = expected_heat_out[i] * 2 / 3
            expected_el_in = expected_heat_out[i] / 3
            expected_balance = i == 3 ? -unmet_demand : 0.0

            @test EnergySystems.calculate_energy_flow(heat_in) ≈ expected_heat_in
            @test EnergySystems.calculate_energy_flow(el_in) ≈ expected_el_in
            @test EnergySystems.calculate_energy_flow(heat_out) ≈ expected_heat_out[i]
            @test isapprox(heat_in.balance, 0.0, atol=1e-9)
            @test isapprox(el_in.balance, 0.0, atol=1e-9)
            @test isapprox(heat_out.balance, expected_balance, atol=1e-9)
        end
        if with_buses
            for (i, bus_name) in enumerate(("TST_BUS_01", "TST_BUS_02"))
                bus = components[bus_name]
                @test isapprox(EnergySystems.balance(bus), 0.0, atol=1e-9)
                @test bus.balance_table[1, 1] ≈ expected_heat_out[i]
            end
        end
        @test isempty(EnergySystems.check_balances_of_components(components, 1e-9))
    finally
        ResieQuasi.close_run(simulation_parameters["run_ID"])
    end
end

@testset "serial_transformer_chain_with_limitations" begin
    for with_buses in (false, true)
        @testset "$(with_buses ? "via buses" : "direct")" begin
            for hp_names in (("TST_HP_01", "TST_HP_02", "TST_HP_03"),
                             ("TST_HP_01", "TST_HP_03", "TST_HP_02"),
                             ("TST_HP_02", "TST_HP_01", "TST_HP_03"),
                             ("TST_HP_02", "TST_HP_03", "TST_HP_01"),
                             ("TST_HP_03", "TST_HP_01", "TST_HP_02"),
                             ("TST_HP_03", "TST_HP_02", "TST_HP_01"))
                @testset "$(join(hp_names, " - "))" begin
                    # First heat pump limits the system to 4500 Wh at the final sink.
                    test_serial_transformer_chain_with_limitations(hp_names, 24000.0, (2000.0, 3000.0, 4500.0);
                                                                   with_buses=with_buses)
                    # The downstream demand limits all upstream heat pumps.
                    test_serial_transformer_chain_with_limitations(hp_names, 12000.0, (4000.0 / 3, 2000.0, 3000.0);
                                                                   with_buses=with_buses)
                end
            end
        end
    end
end
