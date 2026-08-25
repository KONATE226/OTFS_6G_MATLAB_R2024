function T = run_S3_waveform_speed_comparison(params)
%RUN_S3_WAVEFORM_SPEED_COMPARISON Compare OTFS, OFDM and SC versus speed.
% Purpose:
%   Scenario S3: speeds 30, 120 and 500 km/h, EVA, 4-QAM.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   Same QAM order, bandwidth and channel profile for all waveforms.
% Dependencies:
%   Core waveform functions and Communications Toolbox.

T = table();
for speed = [30 120 500]
    for wf = ["OTFS" "OFDM" "SC"]
        p = params;
        p.scenario_id = "S3"; p.waveform = char(wf); p.cpMode = 'CP'; p.qamOrder = 4;
        p.P = 9; p.speedKmh = speed; p.tauMaxUs = 2.51; p.Ni = 1;
        for eb = p.EbN0dB
            p.EbN0dBPoint = eb;
            T = [T; simulate_ber_point(p)]; %#ok<AGROW>
        end
    end
end
save_scenario_result(T, params, 'S3_waveform_speed_comparison');
plot_ber_curves(T, {'waveform','speed_kmh'}, 'S3 — OTFS/OFDM/SC versus mobility', fullfile(params.resultsFigDir, "fig_S3_speed_comparison_" + params.runId));
end
