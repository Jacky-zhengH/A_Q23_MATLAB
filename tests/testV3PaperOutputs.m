function [passed, lines, result, smokePaths] = ...
        testV3PaperOutputs(projectRoot, cfg, paths, migratedState)
%TESTV3PAPEROUTPUTS Synthetic suffix test for all tables and Chinese figures.

v2Result = loadAndValidateV2FormalResult(projectRoot);
state = migratedState;
source = (1:2000)';
destination = (3001:5000)';
copyFields = {'Nc','PieceCount','TotalPairs','AABBCandidates', ...
    'AxisCandidates','GJKCalls','TrueEdges','TimeGenerate','TimeWrap', ...
    'TimeSAP','TimeAxis','TimeGJK','TimeDSU','TotalTime','ErrorCode', ...
    'ErrorMessage','RetryCount'};
for index = 1:numel(copyFields)
    name = copyFields{index};
    state.(name)(destination, :) = v2Result.State.(name)(source, :);
end
state.CompletedFlag(destination) = true;
state.CompletedTrialCount = 5000;
state.FormalElapsedBeforeResume = v2Result.State.FormalElapsedBeforeResume + ...
    sum(state.TotalTime(destination));

localCfg = cfg;
localCfg.BootstrapSamples = 100;
localCfg.BootstrapSeed = 50999999;
smokePaths = makeSmokePaths(fullfile(paths.Validation, 'paper_output_smoke'));
result = finalizeQ23V3Results(state, localCfg, smokePaths, projectRoot);
figureReport = generateQ23V3PaperFigures(result, smokePaths);

requiredTables = {'q2_paper_table.csv','q2_convergence_phi070_full.csv', ...
    'q2_convergence_phi070_paper.csv','q3_paper_table.csv'};
tablesPass = true;
for index = 1:numel(requiredTables)
    tablesPass = tablesPass && exist(fullfile(smokePaths.Tables, ...
        requiredTables{index}), 'file') == 2;
end
fullM = result.ConvergenceFull.M(:)';
paperM = result.ConvergencePaper.M(:)';
sequencePass = isequal(fullM, cfg.ConvergenceFullM) && ...
    isequal(paperM, cfg.ConvergencePaperM);
figurePass = all(figureReport.Created);
passed = tablesPass && sequencePass && figurePass && ...
    result.V2PrefixVerified && result.Config.FormalTrials == 5000 && ...
    all(isinf([result.Q3.BootstrapMedian result.Q3.N90_CI_Low ...
        result.Q3.N90_CI_High]) | ...
        [result.Q3.BootstrapMedian result.Q3.N90_CI_Low ...
        result.Q3.N90_CI_High] == fix([result.Q3.BootstrapMedian ...
        result.Q3.N90_CI_Low result.Q3.N90_CI_High]));
lines = {sprintf(['V3 paper outputs tables=%d convergence=%d figures=%d ' ...
    'fontRole=%s discreteN90=1 PASS=%d'], tablesPass, sequencePass, ...
    figurePass, figureReport.FontRole, passed)};
end

function paths = makeSmokePaths(root)
paths.Root = root;
paths.Validation = fullfile(root, 'validation');
paths.Checkpoints = fullfile(root, 'checkpoints');
paths.Logs = fullfile(root, 'logs');
paths.Tables = fullfile(root, 'tables');
paths.Figures = fullfile(root, 'figures');
paths.PaperFigures = fullfile(paths.Figures, 'paper');
paths.AppendixFigures = fullfile(paths.Figures, 'appendix');
names = fieldnames(paths);
for index = 1:numel(names)
    if exist(paths.(names{index}), 'dir') ~= 7, mkdir(paths.(names{index})); end
end
end
