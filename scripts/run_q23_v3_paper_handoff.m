function report = run_q23_v3_paper_handoff()
%RUN_Q23_V3_PAPER_HANDOFF Generate frozen Q2/Q3 paper materials only.
%   This entry never calls the Monte Carlo compute path.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
resultPath = fullfile(projectRoot, 'output', 'V3', ...
    'q23_v3_formal_results.mat');
if exist(resultPath, 'file') ~= 2
    error('run_q23_v3_paper_handoff:MissingFormalResult', ...
        'Missing frozen V3 result: %s', resultPath);
end
loaded = load(resultPath, 'result');
result = loaded.result;
validateFormalState(result.State, result.Config);
if result.Config.FormalTrials ~= 5000 || ...
        sum(result.State.CompletedFlag) ~= 5000
    error('run_q23_v3_paper_handoff:IncompleteV3', ...
        'Frozen V3 result must be 5000/5000 complete.');
end
if ~isfield(result, 'V2PrefixVerified') || ~result.V2PrefixVerified
    error('run_q23_v3_paper_handoff:UnverifiedV2Prefix', ...
        'Frozen V2 prefix verification is missing or false.');
end
report = generateQ23V3PaperHandoff(result, projectRoot);
fprintf(1, 'Q23 V3 PAPER HANDOFF COMPLETE\n');
fprintf(1, 'MonteCarloExecuted=0 Completed=%d/%d FontRole=%s\n', ...
    report.CompletedTrials, report.FormalTrials, report.FontRole);
end
