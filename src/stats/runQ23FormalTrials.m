function state = runQ23FormalTrials(cfg, paths)
%RUNQ23FORMALTRIALS Resume-safe serial 3000-Trial production loop.

[state, resumed, sourcePath] = loadFormalCheckpoint(paths, cfg);
if resumed
    fprintf(1, 'RESUME checkpoint=%s completed=%d/%d\n', ...
        sourcePath, sum(state.CompletedFlag), cfg.FormalTrials);
else
    fprintf(1, 'START NEW FORMAL RUN trials=%d\n', cfg.FormalTrials);
end
runTimer = tic;

for trialIndex = 1:cfg.FormalTrials
    if state.CompletedFlag(trialIndex)
        continue;
    end
    seed = cfg.BaseSeedFormal + trialIndex;
    success = false;
    for attempt = 1:2
        try
            fullResult = runSingleQ23Trial(seed, cfg, false);
            compact = compactTrialResult(fullResult);
            state.Nc(trialIndex) = compact.Nc;
            state.PieceCount(trialIndex) = compact.PieceCount;
            state.TotalPairs(trialIndex) = compact.TotalPossiblePairs;
            state.AABBCandidates(trialIndex) = compact.AABBCandidates;
            state.AxisCandidates(trialIndex) = compact.AxisCandidates;
            state.GJKCalls(trialIndex) = compact.GJKCalls;
            state.TrueEdges(trialIndex) = compact.TrueEdges;
            state.TimeGenerate(trialIndex) = compact.TimeGenerate;
            state.TimeWrap(trialIndex) = compact.TimeWrap;
            state.TimeSAP(trialIndex) = compact.TimeSAP;
            state.TimeAxis(trialIndex) = compact.TimeAxis;
            state.TimeGJK(trialIndex) = compact.TimeGJK;
            state.TimeDSU(trialIndex) = compact.TimeDSU;
            state.TotalTime(trialIndex) = compact.TotalTime;
            state.CompletedFlag(trialIndex) = true;
            state.CompletedTrialCount = sum(state.CompletedFlag);
            state.RetryCount(trialIndex) = attempt - 1;
            success = true;
            clear fullResult compact;
            break;
        catch exception
            state.ErrorCode{trialIndex} = exception.identifier;
            state.ErrorMessage{trialIndex} = exception.message;
            state.RetryCount(trialIndex) = attempt;
            if ~isempty(strfind(exception.identifier, 'GJKNotConverged')) %#ok<STREMP>
                saveGJKFailureDiagnostic(trialIndex, seed, cfg, paths, exception);
            end
            state.FormalElapsedBeforeResume = state.FormalElapsedBeforeResume + toc(runTimer);
            saveFormalCheckpointSafe(state, cfg, paths);
            runTimer = tic;
            fprintf(1, 'Trial %d seed=%d attempt=%d ERROR %s: %s\n', ...
                trialIndex, seed, attempt, exception.identifier, exception.message);
            if attempt == 2
                error('runQ23FormalTrials:RepeatedTrialFailure', ...
                    'Trial %d seed %d failed twice; formal run stopped.', trialIndex, seed);
            end
        end
    end
    if ~success
        error('runQ23FormalTrials:UnexpectedState', 'Trial did not complete.');
    end

    completed = state.CompletedTrialCount;
    if mod(completed, cfg.CheckpointEvery) == 0
        elapsedNow = toc(runTimer);
        state.FormalElapsedBeforeResume = state.FormalElapsedBeforeResume + elapsedNow;
        saveFormalCheckpointSafe(state, cfg, paths);
        runTimer = tic;
    end
    if mod(completed, cfg.SnapshotEvery) == 0
        writeFormalSnapshot(state, cfg, paths);
    end
    if mod(completed, cfg.ProgressPrintEvery) == 0 || completed == 1
        appendFormalProgress(state, cfg, paths, toc(runTimer), trialIndex);
    end
end

state.FormalElapsedBeforeResume = state.FormalElapsedBeforeResume + toc(runTimer);
state.CompletedTrialCount = sum(state.CompletedFlag);
saveFormalCheckpointSafe(state, cfg, paths);
end
