function [state, resumed] = migrateV2StateToV3(projectRoot, cfg, paths)
%MIGRATEV2STATETOV3 Import frozen V2 Trials 1..3000 exactly once.

v2Result = loadAndValidateV2FormalResult(projectRoot);
primary = fullfile(paths.Checkpoints, 'formal_checkpoint.mat');
backup = fullfile(paths.Checkpoints, 'formal_checkpoint_backup.mat');
if exist(primary, 'file') == 2 || exist(backup, 'file') == 2
    [state, resumed, sourcePath] = loadFormalCheckpoint(paths, cfg);
    if ~resumed
        error('migrateV2StateToV3:CheckpointLoadFailure', ...
            'A V3 checkpoint exists but cannot be loaded.');
    end
    validateV3PrefixAgainstV2(state, v2Result.State);
    fprintf(1, 'RESUME V3 CHECKPOINT %d/%d source=%s\n', ...
        sum(state.CompletedFlag), cfg.FormalTrials, sourcePath);
    return;
end

state = initializeFormalState(cfg);
prefixCount = cfg.V2ImportedTrials;
vectorFields = {'TrialIndex','Seed','Nc','PieceCount','TotalPairs', ...
    'AABBCandidates','AxisCandidates','GJKCalls','TrueEdges', ...
    'TimeGenerate','TimeWrap','TimeSAP','TimeAxis','TimeGJK','TimeDSU', ...
    'TotalTime','ErrorCode','ErrorMessage','RetryCount','CompletedFlag'};
for index = 1:numel(vectorFields)
    name = vectorFields{index};
    state.(name)(1:prefixCount, :) = v2Result.State.(name)(1:prefixCount, :);
end
state.CompletedTrialCount = prefixCount;
state.FormalElapsedBeforeResume = v2Result.State.FormalElapsedBeforeResume;
state.CompletedFlag(prefixCount+1:end) = false;
state.Seed = cfg.BaseSeedFormal + state.TrialIndex;
validateV3PrefixAgainstV2(state, v2Result.State);

if any(state.CompletedFlag(prefixCount+1:end))
    error('migrateV2StateToV3:UnexpectedCompletion', ...
        'Trials 3001..5000 must be incomplete after migration.');
end
saveFormalCheckpointSafe(state, cfg, paths);
writeFormalSnapshot(state, cfg, paths);
resumed = false;
fprintf(1, 'IMPORT V2 FORMAL STATE 3000/5000\n');
end
