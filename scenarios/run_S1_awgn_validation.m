function T = run_S1_awgn_validation(params)
%RUN_S1_AWGN_VALIDATION Validate OTFS BER against theoretical 4-QAM AWGN.
% Purpose:
%   Scenario S1: AWGN, P=1, no Doppler, OTFS, 4-QAM.
% Inputs:
%   params - base simulation parameters.
% Outputs:
%   T - scenario result table (colonnes standard uniquement).
% Fix:
%   theoretical_BER est utilise pour le plot et le CSV mais n'est PAS
%   inclus dans T retourne, pour eviter l'erreur de concatenation dans
%   main_run_all (tables avec nombre de colonnes different).

p = params;
p.scenario_id = "S1";
p.waveform    = 'OTFS';
p.cpMode      = 'CP';
p.qamOrder    = 4;
p.P           = 1;
p.speedKmh    = 0;
p.tauMaxUs    = 0;
p.Ni          = 0;

T = table();
for eb = p.EbN0dB
    p.EbN0dBPoint = eb;
    T = [T; simulate_ber_point(p)]; %#ok<AGROW>
end

% Ajouter theoretical_BER UNIQUEMENT pour le CSV et le plot
% --> ne pas l'inclure dans T retournee (evite l'erreur de vertcat)
Tsave = T;
Tsave.theoretical_BER = theoretical_qpsk_ber(T.EbN0_dB);
save_scenario_result(Tsave, params, 'S1_awgn_validation');

% Figure
outBase = fullfile(params.resultsFigDir, ...
    "fig_S1_awgn_validation_" + params.runId);
fig = figure('Visible', 'off');
semilogy(Tsave.EbN0_dB, max(Tsave.BER,            1e-8), '-o', ...
         'Color', [0.20 0.63 0.17], 'LineWidth', 1.6, 'MarkerSize', 6, ...
         'MarkerFaceColor', [0.20 0.63 0.17], 'DisplayName', 'OTFS simulé');
semilogy(Tsave.EbN0_dB, max(Tsave.theoretical_BER, 1e-8), '--s', ...
         'Color', [0.89 0.10 0.11], 'LineWidth', 1.6, 'MarkerSize', 6, ...
         'MarkerFaceColor', [0.89 0.10 0.11], 'DisplayName', 'Théorique 4-QAM');
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('BER');
title('S1 — Validation AWGN : OTFS simulé vs théorique 4-QAM', 'FontSize', 12, 'FontWeight', 'bold');
legend('OTFS simulé', 'Théorique 4-QAM', 'Location', 'northeast', 'FontSize', 9);
ylim([1e-8 1]);
savefig(fig, outBase + ".fig");
exportgraphics(fig, outBase + ".png", 'Resolution', 300);
close(fig);

% T est retournee SANS theoretical_BER → compatible avec main_run_all
end