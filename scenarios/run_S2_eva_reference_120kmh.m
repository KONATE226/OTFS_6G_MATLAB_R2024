function T = run_S2_eva_reference_120kmh(params)
%RUN_S2_EVA_REFERENCE_120KMH Validate OTFS on EVA at 120 km/h.
% Purpose:
%   Scenario S2: OTFS, EVA, v=120 km/h, 4-QAM.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   Perfect CSI and LMMSE detection.
% Dependencies:
%   Core OTFS functions and Communications Toolbox.

p = params;
p.scenario_id = "S2";
p.waveform = 'OTFS'; p.cpMode = 'CP'; p.qamOrder = 4; p.P = 9; p.speedKmh = 120; p.tauMaxUs = 2.51; p.Ni = 1;
T = table();
for eb = p.EbN0dB
    p.EbN0dBPoint = eb;
    T = [T; simulate_ber_point(p)]; %#ok<AGROW>
end
save_scenario_result(T, params, 'S2_eva_reference_120kmh');
plot_ber_curves(T, {'waveform'}, 'S2 — EVA reference at 120 km/h', fullfile(params.resultsFigDir, "fig_S2_reference_" + params.runId));
end
