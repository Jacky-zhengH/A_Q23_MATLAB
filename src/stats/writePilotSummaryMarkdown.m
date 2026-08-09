function writePilotSummaryMarkdown(trials, summary, cfg, outputRoot)
%WRITEPILOTSUMMARYMARKDOWN Human-readable current V1 result snapshot.

path = fullfile(outputRoot, 'pilot_summary.md');
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, '# Q23 V1 Pilot summary\r\n\r\n');
fprintf(fileID, '> PILOT ONLY: %d trials; not a formal Q2/Q3 answer.\r\n\r\n', numel(trials));
fprintf(fileID, 'Wall time: %.6g s; mean stored Trial time: %.6g s.\r\n\r\n', ...
    summary.PilotWallTime, mean([trials.TotalTime]));
fprintf(fileID, '| MediumCount | ActualPhi | Probability | Wilson 95%% CI |\r\n');
fprintf(fileID, '|---:|---:|---:|---:|\r\n');
for index = 1:numel(cfg.TargetCounts)
    fprintf(fileID, '| %d | %.8f%% | %.6f | [%.6f, %.6f] |\r\n', ...
        cfg.TargetCounts(index), 100 * cfg.TargetActualPhi(index), ...
        summary.Probability(index), summary.WilsonLow(index), summary.WilsonHigh(index));
end
fprintf(fileID, '\r\n');
if isfinite(summary.PilotCriticalCount)
    fprintf(fileID, 'PILOT Q3: count=%d, actual phi=%.8f%%.\r\n', ...
        summary.PilotCriticalCount, 100 * summary.PilotCriticalPhi);
else
    fprintf(fileID, 'PILOT Q3: NOT_REACHED_WITHIN_NMAX.\r\n');
end
end
