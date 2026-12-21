using OrderedCollections: OrderedDict

function get_energy_system_serial_transformer_chain(hp_names, demand_power; with_buses=false)
    hp_1, hp_2, hp_3 = hp_names
    components_config = OrderedDict{String,Any}("TST_SRC_01" => Dict{String,Any}(
                                                                    "type" => "FlexibleSupply",
                                                                    "medium" => "m_h_w_lt1",
                                                                    "output_refs" => [hp_1],
                                                                    "constant_power" => 24000.0,
                                                                    "constant_temperature" => 20.0,
                                                                ),
                                                "TST_GRI_01" => Dict{String,Any}(
                                                                    "type" => "GridSupply",
                                                                    "medium" => "m_e_ac_230v",
                                                                    "output_refs" => [hp_1],
                                                                ),
                                                "TST_GRI_02" => Dict{String,Any}(
                                                                    "type" => "GridSupply",
                                                                    "medium" => "m_e_ac_230v",
                                                                    "output_refs" => [hp_2],
                                                                ),
                                                "TST_GRI_03" => Dict{String,Any}(
                                                                    "type" => "GridSupply",
                                                                    "medium" => "m_e_ac_230v",
                                                                    "output_refs" => [hp_3],
                                                                ),
                                                hp_1 => Dict{String,Any}(
                                                            "type" => "HeatPump",
                                                            "m_el_in" => "m_e_ac_230v",
                                                            "m_heat_in" => "m_h_w_lt1",
                                                            "m_heat_out" => "m_h_w_lt2",
                                                            "output_refs" => [hp_2],
                                                            "model_type" => "simplified",
                                                            "power_th" => 8000.0,
                                                            "cop_function" => "const:3.0",
                                                            "plf_function" => "const:1.0",
                                                            "min_power_function" => "const:0.0",
                                                            "max_power_function" => "const:1.0",
                                                            "min_usage_fraction" => 0.0,
                                                            "power_losses_factor" => 1.0,
                                                            "heat_losses_factor" => 1.0,
                                                            "consider_icing" => false,
                                                            "has_secondary_interface" => false,
                                                            "input_temperature" => 20.0,
                                                            "output_temperature" => 40.0,
                                                        ),
                                                hp_2 => Dict{String,Any}(
                                                            "type" => "HeatPump",
                                                            "m_el_in" => "m_e_ac_230v",
                                                            "m_heat_in" => "m_h_w_lt2",
                                                            "m_heat_out" => "m_h_w_ht1",
                                                            "output_refs" => [hp_3],
                                                            "model_type" => "simplified",
                                                            "power_th" => 24000.0,
                                                            "cop_function" => "const:3.0",
                                                            "plf_function" => "const:1.0",
                                                            "min_power_function" => "const:0.0",
                                                            "max_power_function" => "const:1.0",
                                                            "min_usage_fraction" => 0.0,
                                                            "power_losses_factor" => 1.0,
                                                            "heat_losses_factor" => 1.0,
                                                            "consider_icing" => false,
                                                            "has_secondary_interface" => false,
                                                            "input_temperature" => 40.0,
                                                            "output_temperature" => 60.0,
                                                        ),
                                                hp_3 => Dict{String,Any}(
                                                            "type" => "HeatPump",
                                                            "m_el_in" => "m_e_ac_230v",
                                                            "m_heat_in" => "m_h_w_ht1",
                                                            "m_heat_out" => "m_h_w_ht2",
                                                            "output_refs" => ["TST_DEM_01"],
                                                            "model_type" => "simplified",
                                                            "power_th" => 24000.0,
                                                            "cop_function" => "const:3.0",
                                                            "plf_function" => "const:1.0",
                                                            "min_power_function" => "const:0.0",
                                                            "max_power_function" => "const:1.0",
                                                            "min_usage_fraction" => 0.0,
                                                            "power_losses_factor" => 1.0,
                                                            "heat_losses_factor" => 1.0,
                                                            "consider_icing" => false,
                                                            "has_secondary_interface" => false,
                                                            "input_temperature" => 60.0,
                                                            "output_temperature" => 80.0,
                                                        ),
                                                "TST_DEM_01" => Dict{String,Any}(
                                                                    "type" => "Demand",
                                                                    "medium" => "m_h_w_ht2",
                                                                    "output_refs" => [],
                                                                    "constant_demand" => demand_power,
                                                                    "constant_temperature" => 80.0,
                                                                ))
    if with_buses
        components_config[hp_1]["output_refs"] = ["TST_BUS_01"]
        components_config[hp_2]["output_refs"] = ["TST_BUS_02"]
        components_config["TST_BUS_01"] = Dict{String,Any}(
            "type" => "Bus",
            "medium" => "m_h_w_lt2",
            "connections" => Dict{String,Any}(
                                 "input_order" => [hp_1],
                                 "output_order" => [hp_2],
                                 "energy_flow" => [[1]],
                             ),
        )
        components_config["TST_BUS_02"] = Dict{String,Any}(
            "type" => "Bus",
            "medium" => "m_h_w_ht1",
            "connections" => Dict{String,Any}(
                                 "input_order" => [hp_2],
                                 "output_order" => [hp_3],
                                 "energy_flow" => [[1]],
                             ),
        )
    end
    return components_config
end
