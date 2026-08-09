function writeQ23CsvOutputs(trials, summary, cfg, outputRoot)
%WRITEQ23CSVOUTPUTS Write all requested V1 tables without newer I/O APIs.

tableRoot = fullfile(outputRoot, 'tables');

fileID = openCsv(fullfile(tableRoot, 'q2_counts.csv'));
fprintf(fileID, 'TargetPhi,MediumCount,ActualPhi\r\n');
for index = 1:numel(cfg.TargetCounts)
    fprintf(fileID, '%.12g,%d,%.12g\r\n', cfg.TargetPhi(index), ...
        cfg.TargetCounts(index), cfg.TargetActualPhi(index));
end
fclose(fileID);

fileID = openCsv(fullfile(tableRoot, 'pilot_q2_probability.csv'));
fprintf(fileID, 'MediumCount,TargetPhi,ActualPhi,ConductingTrials,TotalTrials,Probability,WilsonLow,WilsonHigh\r\n');
for index = 1:numel(cfg.TargetCounts)
    fprintf(fileID, '%d,%.12g,%.12g,%d,%d,%.12g,%.12g,%.12g\r\n', ...
        cfg.TargetCounts(index), cfg.TargetPhi(index), cfg.TargetActualPhi(index), ...
        summary.ConductingTrials(index), numel(trials), summary.Probability(index), ...
        summary.WilsonLow(index), summary.WilsonHigh(index));
end
fclose(fileID);

fileID = openCsv(fullfile(tableRoot, 'pilot_nc_samples.csv'));
fprintf(fileID, 'Trial,Seed,Nc,CriticalActualPhi,PieceCount,GJKCalls,TotalTime\r\n');
for index = 1:numel(trials)
    criticalPhi = NaN;
    if isfinite(trials(index).Nc)
        criticalPhi = trials(index).Nc * cfg.MediumVolume / cfg.CubeVolume;
    end
    fprintf(fileID, '%d,%d,%.12g,%.12g,%d,%d,%.12g\r\n', index, ...
        trials(index).Seed, trials(index).Nc, criticalPhi, ...
        trials(index).PieceCount, trials(index).GJKCalls, trials(index).TotalTime);
end
fclose(fileID);

fileID = openCsv(fullfile(tableRoot, 'spatial_filter_performance.csv'));
fprintf(fileID, 'Trial,PieceCount,TotalPairs,AABBCandidates,AxisCandidates,GJKCalls,TrueEdges\r\n');
for index = 1:numel(trials)
    fprintf(fileID, '%d,%d,%.0f,%d,%d,%d,%d\r\n', index, ...
        trials(index).PieceCount, trials(index).TotalPossiblePairs, ...
        trials(index).AABBCandidates, trials(index).AxisCandidates, ...
        trials(index).GJKCalls, trials(index).TrueEdges);
end
fclose(fileID);

fileID = openCsv(fullfile(tableRoot, 'trial_performance.csv'));
fprintf(fileID, ['Trial,Seed,MediumCount,PieceCount,TotalPossiblePairs,' ...
    'AABBCandidates,AxisCandidates,GJKCalls,TrueEdges,TimeGenerate,TimeWrap,' ...
    'TimeSAP,TimeAxis,TimeGJK,TimeDSU,TotalTime\r\n']);
for index = 1:numel(trials)
    item = trials(index);
    fprintf(fileID, ['%d,%d,%d,%d,%.0f,%d,%d,%d,%d,' ...
        '%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g\r\n'], ...
        index, item.Seed, item.MediumCount, item.PieceCount, ...
        item.TotalPossiblePairs, item.AABBCandidates, item.AxisCandidates, ...
        item.GJKCalls, item.TrueEdges, item.TimeGenerate, item.TimeWrap, ...
        item.TimeSAP, item.TimeAxis, item.TimeGJK, item.TimeDSU, item.TotalTime);
end
fclose(fileID);

metricNames = {'PieceCount','TotalPossiblePairs','AABBCandidates', ...
    'AxisCandidates','GJKCalls','TrueEdges','TimeGenerate','TimeWrap', ...
    'TimeSAP','TimeAxis','TimeGJK','TimeDSU','TotalTime'};
fileID = openCsv(fullfile(tableRoot, 'performance_summary.csv'));
fprintf(fileID, 'Metric,Mean,Median,Maximum\r\n');
for metricIndex = 1:numel(metricNames)
    values = zeros(numel(trials), 1);
    for trialIndex = 1:numel(trials)
        values(trialIndex) = trials(trialIndex).(metricNames{metricIndex});
    end
    fprintf(fileID, '%s,%.12g,%.12g,%.12g\r\n', metricNames{metricIndex}, ...
        mean(values), median(values), max(values));
end
fclose(fileID);
end

function fileID = openCsv(path)
fileID = fopen(path, 'w');
if fileID < 0
    error('writeQ23CsvOutputs:OpenFailed', 'Cannot write %s.', path);
end
end
