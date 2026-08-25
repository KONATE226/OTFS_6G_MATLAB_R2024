function T = run_S4_path_count_impact(params)
%RUN_S4_PATH_COUNT_IMPACT Evaluate BER versus number of EVA paths.
% Purpose:
%   Scenario S4: P = 1, 3, 6, 9 at 120 km/h, for OTFS, OFDM and SC.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   Reduced EVA subsets use first P taps and are normalized.
%   Same QAM order, bandwidth and channel profile for all waveforms.
% Dependencies:
%   Core waveform functions and Communications Toolbox.

T = table();
for Pval = [1 3 6 9]
    for wf = ["OTFS" "OFDM" "SC"]
        p = params;
        p.scenario_id = "S4"; p.waveform = char(wf); p.cpMode = 'CP'; p.qamOrder = 4;
        p.P = Pval; p.speedKmh = 120; p.tauMaxUs = 2.51; p.Ni = 1;
        for eb = p.EbN0dB
            p.EbN0dBPoint = eb;
            T = [T; simulate_ber_point(p)]; %#ok<AGROW>
        end
    end
end
save_scenario_result(T, params, 'S4_path_count_impact');
plot_ber_curves(T, {'waveform','P'}, 'S4 — Impact du nombre de trajets P (OTFS/OFDM/SC)', fullfile(params.resultsFigDir, "fig_S4_path_count_" + params.runId));
end