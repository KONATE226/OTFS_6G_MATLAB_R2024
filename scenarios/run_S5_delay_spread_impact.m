function T = run_S5_delay_spread_impact(params)
%RUN_S5_DELAY_SPREAD_IMPACT Evaluate BER versus maximum delay spread.
% Purpose:
%   Scenario S5: tauMax = 0.5, 1, 2.51 and 5 us, for OTFS, OFDM and SC.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   EVA delays are scaled to the requested tauMax.
%   Same QAM order, bandwidth and channel profile for all waveforms.
% Dependencies:
%   Core waveform functions and Communications Toolbox.

T = table();
for tau = [0.5 1 2.51 5]
    for wf = ["OTFS" "OFDM" "SC"]
        p = params;
        p.scenario_id = "S5"; p.waveform = char(wf); p.cpMode = 'CP'; p.qamOrder = 4;
        p.P = 9; p.speedKmh = 120; p.tauMaxUs = tau; p.Ni = 1;
        for eb = p.EbN0dB
            p.EbN0dBPoint = eb;
            T = [T; simulate_ber_point(p)]; %#ok<AGROW>
        end
    end
end
save_scenario_result(T, params, 'S5_delay_spread_impact');
plot_ber_curves(T, {'waveform','tau_max_us'}, 'S5 — Impact du retard maximal (OTFS/OFDM/SC)', fullfile(params.resultsFigDir, "fig_S5_delay_spread_" + params.runId));
end