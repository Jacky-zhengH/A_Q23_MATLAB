function state = initializeFormalState(cfg)
%INITIALIZEFORMALSTATE Preallocate scalar-only formal Trial records.

count = cfg.FormalTrials;
state.CompletedTrialCount = 0;
state.TrialIndex = (1:count)';
state.Seed = cfg.BaseSeedFormal + state.TrialIndex;
state.Nc = NaN(count, 1);
state.PieceCount = NaN(count, 1);
state.TotalPairs = NaN(count, 1);
state.AABBCandidates = NaN(count, 1);
state.AxisCandidates = NaN(count, 1);
state.GJKCalls = NaN(count, 1);
state.TrueEdges = NaN(count, 1);
state.TimeGenerate = NaN(count, 1);
state.TimeWrap = NaN(count, 1);
state.TimeSAP = NaN(count, 1);
state.TimeAxis = NaN(count, 1);
state.TimeGJK = NaN(count, 1);
state.TimeDSU = NaN(count, 1);
state.TotalTime = NaN(count, 1);
state.ErrorCode = repmat({''}, count, 1);
state.ErrorMessage = repmat({''}, count, 1);
state.RetryCount = zeros(count, 1);
state.CompletedFlag = false(count, 1);
state.FormalElapsedBeforeResume = 0;
end
