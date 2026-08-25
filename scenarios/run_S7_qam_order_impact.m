function T = run_S7_qam_order_impact(params)
%RUN_S7_QAM_ORDER_IMPACT Evaluate BER versus QAM order.
% Purpose:
%   Scenario S7: 4-QAM, 16-QAM and 64-QAM at 120 km/h, for OTFS, OFDM and SC.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - result table.
% Assumptions:
%   Same EVA channel for all waveforms; LMMSE (OTFS), ZF (OFDM), MMSE (SC).
% Dependencies:
%   Core waveform functions and Communications Toolbox.

T = table();
for Mqam = [4 16 64]
    for wf = ["OTFS" "OFDM" "SC"]
        p = params;
        p.scenario_id = "S7"; p.waveform = char(wf); p.cpMode = 'CP'; p.qamOrder = Mqam;
        p.P = 9; p.speedKmh = 120; p.tauMaxUs = 2.51; p.Ni = 1;
        for eb = p.EbN0dB
            p.EbN0dBPoint = eb;
            T = [T; simulate_ber_point(p)]; %#ok<AGROW>
        end
    end
end
save_scenario_result(T, params, 'S7_qam_order_impact');
plot_ber_curves(T, {'waveform','qam_order'}, 'S7 — Impact de l''ordre de modulation (OTFS/OFDM/SC)', fullfile(params.resultsFigDir, "fig_S7_qam_order_" + params.runId));
end