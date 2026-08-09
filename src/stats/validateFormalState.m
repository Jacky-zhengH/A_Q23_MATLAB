function validateFormalState(state, cfg)
%VALIDATEFORMALSTATE Enforce all 3000-sample completeness invariants.

if sum(state.CompletedFlag) ~= cfg.FormalTrials
    error('validateFormalState:Incomplete', 'Formal Trials are incomplete.');
end
expectedSeeds = cfg.BaseSeedFormal + (1:cfg.FormalTrials)';
if ~isequal(state.Seed(:), expectedSeeds) || numel(unique(state.Seed)) ~= cfg.FormalTrials
    error('validateFormalState:SeedFailure', 'Seeds are missing, duplicated or discontinuous.');
end
nc = state.Nc;
if any(isnan(nc)) || any(~isinf(nc) & (nc < 1 | nc > cfg.Nmax | nc ~= round(nc)))
    error('validateFormalState:NcFailure', 'Nc contains an invalid value.');
end
k = zeros(1, numel(cfg.TargetCounts));
for index = 1:numel(k), k(index) = sum(nc <= cfg.TargetCounts(index)); end
if any(diff(k) < 0)
    error('validateFormalState:MonotonicityFailure', 'Formal Q2 counts are not monotone.');
end
end
