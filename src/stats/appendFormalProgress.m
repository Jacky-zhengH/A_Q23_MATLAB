function appendFormalProgress(state, cfg, paths, runElapsed, trialIndex)
%APPENDFORMALPROGRESS Print and persist a compact ASCII progress line.

completed = find(state.CompletedFlag);
count = numel(completed);
nc = state.Nc(completed);
k = zeros(1, numel(cfg.TargetCounts));
for index = 1:numel(k), k(index) = sum(nc <= cfg.TargetCounts(index)); end
elapsed = state.FormalElapsedBeforeResume + runElapsed;
meanTime = elapsed / max(1, count);
remaining = cfg.FormalTrials - count;
eta = meanTime * remaining;
line = sprintf(['Trial %d/%d Completed=%d Elapsed=%.3f MeanTrialTime=%.6f ' ...
    'ETA=%.3f FiniteNcCount=%d K354=%d K424=%d K495=%d K707=%d'], ...
    trialIndex, cfg.FormalTrials, count, elapsed, meanTime, eta, ...
    sum(isfinite(nc)), k(1), k(2), k(3), k(4));
fprintf(1, '%s\n', line);
fileID = fopen(fullfile(paths.Logs, 'formal_progress.log'), 'a');
if fileID < 0, error('Cannot append formal progress log.'); end
fprintf(fileID, '%s\r\n', line);
fclose(fileID);
end
