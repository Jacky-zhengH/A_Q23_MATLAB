function [passed, lines] = testFormalCheckpointAndFinalization(cfg, paths)
%TESTFORMALCHECKPOINTANDFINALIZATION Small synthetic persistence/output gate.

localCfg = cfg;
localCfg.FormalTrials = 4;
localCfg.BaseSeedFormal = 99000000;
localCfg.BootstrapSamples = 20;
localCfg.BootstrapSeed = 99010000;
smokeRoot = fullfile(paths.Validation, 'formal_io_smoke');
smokePaths.Root = smokeRoot;
smokePaths.Checkpoints = fullfile(smokeRoot, 'checkpoints');
smokePaths.Tables = fullfile(smokeRoot, 'tables');
smokePaths.Logs = fullfile(smokeRoot, 'logs');
smokePaths.Figures = fullfile(smokeRoot, 'figures');
smokePaths.Validation = fullfile(smokeRoot, 'validation');
names = fieldnames(smokePaths);
for index = 1:numel(names)
    if exist(smokePaths.(names{index}), 'dir') ~= 7
        mkdir(smokePaths.(names{index}));
    end
end

state = initializeFormalState(localCfg);
state.CompletedFlag(:) = true;
state.CompletedTrialCount = localCfg.FormalTrials;
state.Nc = [354; 424; 495; Inf];
numericFields = {'PieceCount','TotalPairs','AABBCandidates','AxisCandidates', ...
    'GJKCalls','TrueEdges','TimeGenerate','TimeWrap','TimeSAP','TimeAxis', ...
    'TimeGJK','TimeDSU','TotalTime'};
for index = 1:numel(numericFields)
    state.(numericFields{index})(:) = (1:localCfg.FormalTrials)';
end

saveFormalCheckpointSafe(state, localCfg, smokePaths);
state.FormalElapsedBeforeResume = 12.5;
saveFormalCheckpointSafe(state, localCfg, smokePaths);
[loaded, resumed, source] = loadFormalCheckpoint(smokePaths, localCfg);
result = finalizeQ23V2Results(loaded, localCfg, smokePaths);
primaryExists = exist(fullfile(smokePaths.Checkpoints, 'formal_checkpoint.mat'), 'file') == 2;
backupExists = exist(fullfile(smokePaths.Checkpoints, 'formal_checkpoint_backup.mat'), 'file') == 2;
csvExists = exist(fullfile(smokePaths.Tables, 'q2_formal_probability.csv'), 'file') == 2 && ...
    exist(fullfile(smokePaths.Tables, 'q3_formal_threshold.csv'), 'file') == 2 && ...
    exist(fullfile(smokePaths.Tables, 'formal_nc_samples.csv'), 'file') == 2 && ...
    exist(fullfile(smokePaths.Tables, 'formal_performance_summary.csv'), 'file') == 2;

% Exercise real skip-and-resume behavior with two pre-completed records.
resumeRoot = fullfile(paths.Validation, 'formal_resume_smoke');
resumePaths = smokePaths;
resumePaths.Root = resumeRoot;
resumePaths.Checkpoints = fullfile(resumeRoot, 'checkpoints');
resumePaths.Tables = fullfile(resumeRoot, 'tables');
resumePaths.Logs = fullfile(resumeRoot, 'logs');
resumeNames = {'Root','Checkpoints','Tables','Logs'};
for index = 1:numel(resumeNames)
    if exist(resumePaths.(resumeNames{index}), 'dir') ~= 7
        mkdir(resumePaths.(resumeNames{index}));
    end
end
resumeCfg = localCfg;
resumeCfg.CheckpointEvery = 2;
resumeCfg.ProgressPrintEvery = 1;
resumeCfg.SnapshotEvery = 2;
partial = initializeFormalState(resumeCfg);
partial.CompletedFlag(1:2) = true;
partial.CompletedTrialCount = 2;
partial.Nc(1:2) = [Inf; Inf];
for index = 1:numel(numericFields)
    partial.(numericFields{index})(1:2) = -1;
end
saveFormalCheckpointSafe(partial, resumeCfg, resumePaths);
resumedState = runQ23FormalTrials(resumeCfg, resumePaths);
resumePass = all(resumedState.CompletedFlag) && ...
    all(resumedState.TotalTime(1:2) == -1) && ...
    all(resumedState.Seed == resumeCfg.BaseSeedFormal + (1:4)');

passed = resumed && ~isempty(source) && primaryExists && backupExists && ...
    csvExists && isequal(loaded.Nc, state.Nc) && ...
    result.Q2.TotalTrials(1) == 4 && resumePass;
lines = {sprintf(['Formal IO smoke resumed=%d primary=%d backup=%d csv=%d ' ...
    'skipResume=%d bootstrapFiniteRate=%.6f PASS=%d'], resumed, primaryExists, ...
    backupExists, csvExists, resumePass, result.Bootstrap.FiniteRate, passed)};
end
