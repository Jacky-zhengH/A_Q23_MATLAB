function writeFormalSnapshot(state, cfg, paths)
%WRITEFORMALSNAPSHOT Text-level evidence every configured 100 completions.

completed = find(state.CompletedFlag);
completedCount = numel(completed);
path = fullfile(paths.Checkpoints, sprintf('snapshot_%04d.csv', completedCount));
nc = state.Nc(completed);
k = zeros(1, numel(cfg.TargetCounts));
for index = 1:numel(k), k(index) = sum(nc <= cfg.TargetCounts(index)); end
p = k / completedCount;
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, ['Trial,Seed,Nc,K354,K424,K495,K707,' ...
    'P354,P424,P495,P707,CompletedTrials\r\n']);
for row = 1:completedCount
    trial = completed(row);
    fprintf(fileID, '%d,%d,%.12g,%d,%d,%d,%d,%.12g,%.12g,%.12g,%.12g,%d\r\n', ...
        trial, state.Seed(trial), state.Nc(trial), k(1), k(2), k(3), k(4), ...
        p(1), p(2), p(3), p(4), completedCount);
end
end
