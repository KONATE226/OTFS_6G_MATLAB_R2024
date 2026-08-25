function T = scenario_table()
%SCENARIO_TABLE Return the thesis scenario definition table.
% Purpose:
%   Document S1-S9 in MATLAB table form.
% Inputs:
%   None.
% Outputs:
%   T - scenario metadata table.
% Assumptions:
%   Scenario scripts use matching IDs.
% Dependencies:
%   MATLAB table support.

ids = ("S" + string(1:9)).';
desc = [
    "AWGN validation";
    "EVA reference at 120 km/h";
    "OTFS versus OFDM versus SC versus speed";
    "Impact of path count";
    "Impact of delay spread";
    "Extreme Doppler and exploratory LEO";
    "Impact of QAM order";
    "CP-OTFS versus RCP-OTFS";
    "Complexity and energy";];
mainStudy = [true; true; true; true; true; true; true; true; true; false; false; false];
T = table(ids, desc, mainStudy, 'VariableNames', {'scenario_id','description','main_study'});
end
