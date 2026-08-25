function T = run_S6_extreme_doppler_leo(params)
%RUN_S6_EXTREME_DOPPLER_LEO Evaluate robustness under extreme Doppler.
% Purpose:
%   Scenario S6: 500, 1000 and 27000 km/h, exploratory LEO case.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   The 27000 km/h case with 15 kHz spacing is exploratory.
% Dependencies:
%   Core waveform functions and Communications Toolbox.

warning(['S6 LEO case is exploratory with DeltaF=15 kHz. ', ...
    'Operational NTN/LEO simulations require adapted numerology and Doppler compensation.']);
T = table();
for speed = [500 1000 27000]
    for wf = ["OTFS" "OFDM" "SC"]
        p = params;
        p.scenario_id = "S6"; p.waveform = char(wf); p.cpMode = 'CP'; p.qamOrder = 4;
        p.P = 9; p.speedKmh = speed; p.tauMaxUs = 2.51; p.Ni = 1;
        for eb = p.EbN0dB
            p.EbN0dBPoint = eb;
            T = [T; simulate_ber_point(p)]; %#ok<AGROW>
        end
    end
end
save_scenario_result(T, params, 'S6_extreme_doppler_leo');
plot_ber_curves(T, {'waveform','speed_kmh'}, 'S6 — Extreme Doppler / exploratory LEO', fullfile(params.resultsFigDir, "fig_S6_extreme_doppler_" + params.runId), 1);
end