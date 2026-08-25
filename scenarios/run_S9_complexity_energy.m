function T = run_S9_complexity_energy(params)
%RUN_S9_COMPLEXITY_ENERGY Compare complexity and estimated energy per bit.
% Purpose:
%   Scenario S9: OFDM-ZF, SC-FDE, OTFS-MP and OTFS-LMMSE.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - standard result table with complexity columns populated.
% Assumptions:
%   Analytical operation counts are used; values are not CPU profiling results.
% Dependencies:
%   Core complexity model and plotting helpers.

p = params;
p.scenario_id = "S9"; p.qamOrder = 4; p.P = 9; p.speedKmh = 120; p.tauMaxUs = 2.51;
C = complexity_energy_model(p);
T = table();
for i = 1:height(C)
    name = string(C.system(i));
    if contains(name, "OFDM")
        waveform = "OFDM";
    elseif contains(name, "SC")
        waveform = "SC";
    else
        waveform = name;
    end
    row = table("S9", waveform, "NA", p.speedKmh, p.qamOrder, p.P, p.tauMaxUs, NaN, ...
        NaN, NaN, NaN, NaN, NaN, 0, NaN, C.complexity_ops_per_symbol(i), C.energy_per_bit_J(i), ...
        'VariableNames', {'scenario_id','waveform','cp_mode','speed_kmh','qam_order','P','tau_max_us','EbN0_dB','BER','Nbits','Nerrors','CI95_low','CI95_high','runtime_s','spectral_efficiency','complexity_ops_per_symbol','energy_per_bit_J'});
    T = [T; row]; %#ok<AGROW>
end
save_scenario_result(T, params, 'S9_complexity_energy');
plot_complexity_energy(T, 'S9 — Complexity per symbol and estimated energy', fullfile(params.resultsFigDir, "fig_S9_complexity_energy_" + params.runId));
end
