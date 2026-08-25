function T = run_S8_cp_vs_rcp_otfs(params)
%RUN_S8_CP_VS_RCP_OTFS Compare CP-OTFS and RCP-OTFS.
% Purpose:
%   Scenario S8: BER and spectral efficiency for CP and RCP modes.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   CP and RCP share the same DD equivalent channel for BER simulation.
% Dependencies:
%   Core OTFS functions and plotting helpers.

T = table();
for speed = [120 500]
    for cpMode = ["CP" "RCP"]
        p = params;
        p.scenario_id = "S8"; p.waveform = 'OTFS'; p.cpMode = char(cpMode); p.qamOrder = 4;
        p.P = 9; p.speedKmh = speed; p.tauMaxUs = 2.51; p.Ni = 1;
        for eb = p.EbN0dB
            p.EbN0dBPoint = eb;
            T = [T; simulate_ber_point(p)]; %#ok<AGROW>
        end
    end
end
save_scenario_result(T, params, 'S8_cp_vs_rcp_otfs');
plot_ber_curves(T, {'cp_mode','speed_kmh'}, 'S8 — CP-OTFS versus RCP-OTFS', fullfile(params.resultsFigDir, "fig_S8_cp_rcp_" + params.runId));
plot_spectral_efficiency(T, 'S8 — CP/RCP spectral efficiency', fullfile(params.resultsFigDir, "fig_S8_cp_rcp_spectral_efficiency_" + params.runId));
end
