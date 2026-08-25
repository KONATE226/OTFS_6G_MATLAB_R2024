function allResults = main_run_all(mode)
%MAIN_RUN_ALL Run the complete OTFS thesis simulation campaign.
% Purpose:
%   Execute S1-S9 by default and keep S10-S12 available as optional studies.
% Inputs:
%   mode - "fast_test" or "publication". Default: "fast_test".
% Outputs:
%   allResults - table aggregating all scenario outputs.
% Assumptions:
%   Run startup_otfs_project first, or call this function from project root.
% Dependencies:
%   Communications Toolbox for QAM mapping; Parallel Computing Toolbox optional.

if nargin < 1
    mode = "fast_test";
end
startup_otfs_project();
params = default_params(mode);
params = validate_params(params);

fprintf('\n=== OTFS 6G simulation campaign: %s ===\n', mode);
fprintf('Run ID: %s\n', params.runId);

scenarioFunctions = { ...
    @run_S1_awgn_validation, ...
    @run_S2_eva_reference_120kmh, ...
    @run_S3_waveform_speed_comparison, ...
    @run_S4_path_count_impact, ...
    @run_S5_delay_spread_impact, ...
    @run_S6_extreme_doppler_leo, ...
    @run_S7_qam_order_impact, ...
    
    @run_S8_cp_vs_rcp_otfs, ...
    @run_S9_complexity_energy};

% Colonnes standard communes a tous les scenarios
STD_COLS = {'scenario_id','waveform','cp_mode','speed_kmh','qam_order', ...
            'P','tau_max_us','EbN0_dB','BER','Nbits','Nerrors', ...
            'CI95_low','CI95_high','runtime_s','spectral_efficiency', ...
            'complexity_ops_per_symbol','energy_per_bit_J'};

allResults = table();
for i = 1:numel(scenarioFunctions)
    fn = scenarioFunctions{i};
    fprintf('\n--- Running %s ---\n', func2str(fn));
    try
        Ti = fn(params);
        if istable(Ti) && ~isempty(Ti)
            % Garder uniquement les colonnes standard pour la concatenation
            % (certains scenarios ajoutent des colonnes supplementaires
            %  ex. theoretical_BER dans S1)
            keepCols = intersect(Ti.Properties.VariableNames, STD_COLS, 'stable');
            allResults = [allResults; Ti(:, keepCols)]; %#ok<AGROW>
        end
    catch ME
        fprintf('ERREUR dans %s : %s\n', func2str(fn), ME.message);
    end
end

summaryFile = fullfile(params.resultsCsvDir, ...
    sprintf('all_results_%s.csv', params.runId));
if ~isempty(allResults)
    writetable(allResults, summaryFile);
    fprintf('\nResultats globaux sauvegardes :\n%s\n', summaryFile);
end

if ~isempty(allResults)
    disp('Tableau recapitulatif final :');
    keep = intersect(allResults.Properties.VariableNames, ...
        {'scenario_id','waveform','cp_mode','speed_kmh','qam_order', ...
         'P','tau_max_us','EbN0_dB','BER','spectral_efficiency'}, 'stable');
    disp(allResults(:, keep));
end
end