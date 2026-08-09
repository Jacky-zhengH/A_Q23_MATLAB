function [passed, lines] = testV3SmallResume(projectRoot, cfg, paths)
%TESTV3SMALLRESUME Import 3000 and compute only synthetic V3 Trials 3001-3002.

v2Result = loadAndValidateV2FormalResult(projectRoot);
localCfg = cfg;
localCfg.FormalTrials = 3002;
localCfg.CheckpointEvery = 1;
localCfg.ProgressPrintEvery = 1;
localCfg.SnapshotEvery = 1;
smokePaths = makeSmokePaths(fullfile(paths.Validation, 'resume_smoke'));
primary = fullfile(smokePaths.Checkpoints, 'formal_checkpoint.mat');
backup = fullfile(smokePaths.Checkpoints, 'formal_checkpoint_backup.mat');
if exist(primary, 'file') ~= 2 && exist(backup, 'file') ~= 2
    state = initializeFormalState(localCfg);
    copyFields = {'TrialIndex','Seed','Nc','PieceCount','TotalPairs', ...
        'AABBCandidates','AxisCandidates','GJKCalls','TrueEdges', ...
        'TimeGenerate','TimeWrap','TimeSAP','TimeAxis','TimeGJK','TimeDSU', ...
        'TotalTime','ErrorCode','ErrorMessage','RetryCount','CompletedFlag'};
    for index = 1:numel(copyFields)
        name = copyFields{index};
        state.(name)(1:3000, :) = v2Result.State.(name);
    end
    state.CompletedTrialCount = 3000;
    state.FormalElapsedBeforeResume = v2Result.State.FormalElapsedBeforeResume;
    saveFormalCheckpointSafe(state, localCfg, smokePaths);
end
state = runQ23FormalTrials(localCfg, smokePaths);
validateV3PrefixAgainstV2(state, v2Result.State);
passed = sum(state.CompletedFlag) == 3002 && ...
    all(isfinite(state.PieceCount(3001:3002))) && ...
    isequal(state.Seed, localCfg.BaseSeedFormal + (1:3002)');
lines = {sprintf('V3 small resume completed=%d/3002 newSeeds=[%d %d] PASS=%d', ...
    sum(state.CompletedFlag), state.Seed(3001), state.Seed(3002), passed)};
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
