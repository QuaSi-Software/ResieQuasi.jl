using Debugger
using Test
using ResieQuasi
using ResieQuasi.EnergySystems

include("../test_util.jl")
include("../serial_transformer_chain_config.jl")

function test_ooo_serial_transformer_chain(hp_names; with_buses=false)
    hp_1, hp_2, hp_3 = hp_names
    components_config = get_energy_system_serial_transformer_chain(hp_names, 24000.0; with_buses=with_buses)

    bus_steps(step) = with_buses ? [("TST_BUS_01", step), ("TST_BUS_02", step)] : Tuple{String,typeof(step)}[]

    # The reset and control steps retain the fixed UAC order. Potential and
    # process steps must follow the actual physical positions of the heat pumps.
    expected = [("TST_DEM_01", EnergySystems.s_reset),
                bus_steps(EnergySystems.s_reset)...,
                ("TST_HP_01", EnergySystems.s_reset),
                ("TST_HP_02", EnergySystems.s_reset),
                ("TST_HP_03", EnergySystems.s_reset),
                ("TST_GRI_01", EnergySystems.s_reset),
                ("TST_GRI_02", EnergySystems.s_reset),
                ("TST_GRI_03", EnergySystems.s_reset),
                ("TST_SRC_01", EnergySystems.s_reset),
                ("TST_DEM_01", EnergySystems.s_control),
                bus_steps(EnergySystems.s_control)...,
                ("TST_HP_01", EnergySystems.s_control),
                ("TST_HP_02", EnergySystems.s_control),
                ("TST_HP_03", EnergySystems.s_control),
                ("TST_GRI_01", EnergySystems.s_control),
                ("TST_GRI_02", EnergySystems.s_control),
                ("TST_GRI_03", EnergySystems.s_control),
                ("TST_SRC_01", EnergySystems.s_control),
                ("TST_DEM_01", EnergySystems.s_process),
                bus_steps(EnergySystems.s_process)...,
                (hp_1, EnergySystems.s_potential),
                (hp_2, EnergySystems.s_potential),
                (hp_3, EnergySystems.s_process),
                (hp_2, EnergySystems.s_process),
                (hp_1, EnergySystems.s_process),
                ("TST_SRC_01", EnergySystems.s_process),
                ("TST_GRI_01", EnergySystems.s_process),
                ("TST_GRI_02", EnergySystems.s_process),
                ("TST_GRI_03", EnergySystems.s_process),
                bus_steps(EnergySystems.s_distribute)...]

    simulation_parameters = get_default_sim_params()
    components = ResieQuasi.load_components(components_config, simulation_parameters)
    ooo = ResieQuasi.calculate_order_of_operations(components)
    @test pwc_steps_astr(expected, ooo) == ""
end

@testset "ooo_serial_transformer_chain" begin
    for with_buses in (false, true)
        @testset "$(with_buses ? "via buses" : "direct")" begin
            test_ooo_serial_transformer_chain(("TST_HP_01", "TST_HP_02", "TST_HP_03"); with_buses=with_buses)
            test_ooo_serial_transformer_chain(("TST_HP_01", "TST_HP_03", "TST_HP_02"); with_buses=with_buses)
            test_ooo_serial_transformer_chain(("TST_HP_02", "TST_HP_01", "TST_HP_03"); with_buses=with_buses)
            test_ooo_serial_transformer_chain(("TST_HP_02", "TST_HP_03", "TST_HP_01"); with_buses=with_buses)
            test_ooo_serial_transformer_chain(("TST_HP_03", "TST_HP_01", "TST_HP_02"); with_buses=with_buses)
            test_ooo_serial_transformer_chain(("TST_HP_03", "TST_HP_02", "TST_HP_01"); with_buses=with_buses)
        end
    end
end
