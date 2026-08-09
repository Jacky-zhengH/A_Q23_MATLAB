function result = finalizeQ23V2Results(state, cfg, paths)
%FINALIZEQ23V2RESULTS Validate, summarize, bootstrap and write formal data.

validateFormalState(state, cfg);
nc = state.Nc(:);
trialCount = cfg.FormalTrials;

pointCount = numel(cfg.TargetCounts);
q2.MediumCount = cfg.TargetCounts(:);
q2.TargetPhi = cfg.TargetPhi(:);
q2.ActualPhi = cfg.TargetActualPhi(:);
q2.ConductingTrials = zeros(pointCount, 1);
q2.TotalTrials = repmat(trialCount, pointCount, 1);
q2.Probability = zeros(pointCount, 1);
q2.WilsonLow = zeros(pointCount, 1);
q2.WilsonHigh = zeros(pointCount, 1);
q2.CIHalfWidth = zeros(pointCount, 1);
for index = 1:pointCount
    q2.ConductingTrials(index) = sum(nc <= q2.MediumCount(index));
    q2.Probability(index) = q2.ConductingTrials(index) / trialCount;
    interval = wilsonInterval(q2.ConductingTrials(index), trialCount, cfg.WilsonZ);
    q2.WilsonLow(index) = interval(1);
    q2.WilsonHigh(index) = interval(2);
    q2.CIHalfWidth(index) = (interval(2) - interval(1)) / 2;
end
if any(diff(q2.Probability) < 0)
    error('finalizeQ23V2Results:Q2Monotonicity', 'Q2 probability is not monotone.');
end

cdfValues = zeros(cfg.Nmax, 1);
for count = 1:cfg.Nmax, cdfValues(count) = mean(nc <= count); end
n90 = find(cdfValues >= 0.90, 1, 'first');
if isempty(n90), n90 = Inf; end
if isfinite(n90)
    actualPhi = n90 * cfg.MediumVolume / cfg.CubeVolume;
    actualPhiPercent = 100 * actualPhi;
    reportedPhiPercent = round(100 * actualPhiPercent) / 100;
else
    actualPhi = NaN;
    actualPhiPercent = NaN;
    reportedPhiPercent = NaN;
end
bootstrap = bootstrapCriticalThreshold(nc, cfg.BootstrapSamples, cfg);

q3.TotalTrials = trialCount;
q3.N90 = n90;
q3.ActualPhi = actualPhi;
q3.ActualPhiPercent = actualPhiPercent;
q3.ReportedPhiPercent = reportedPhiPercent;
q3.BootstrapSamples = cfg.BootstrapSamples;
q3.BootstrapFiniteRate = bootstrap.FiniteRate;
q3.N90_BootstrapMedian = bootstrap.N90Median;
q3.N90_CI_Low = bootstrap.N90Low;
q3.N90_CI_High = bootstrap.N90High;
q3.PhiPercent_BootstrapMedian = bootstrap.PhiPercentMedian;
q3.PhiPercent_CI_Low = bootstrap.PhiPercentLow;
q3.PhiPercent_CI_High = bootstrap.PhiPercentHigh;

writeQ2(q2, fullfile(paths.Tables, 'q2_formal_probability.csv'));
writeQ3(q3, fullfile(paths.Tables, 'q3_formal_threshold.csv'));
writeNc(state, cfg, fullfile(paths.Tables, 'formal_nc_samples.csv'));
writePerformance(state, fullfile(paths.Tables, 'formal_performance_summary.csv'));

result.Config = cfg;
result.State = state;
result.Q2 = q2;
result.Q3 = q3;
result.Bootstrap = bootstrap;
result.EmpiricalCDF = cdfValues;
result.ErrorTrialCount = sum(~cellfun('isempty', state.ErrorCode));
result.RetriedTrialCount = sum(state.RetryCount > 0);
save(fullfile(paths.Root, 'q23_v2_formal_results.mat'), 'result', '-v7');
end

function writeQ2(q2, path)
fileID = openFile(path);
fprintf(fileID, ['MediumCount,TargetPhi,ActualPhi,ConductingTrials,' ...
    'TotalTrials,Probability,WilsonLow,WilsonHigh,CIHalfWidth\r\n']);
for index = 1:numel(q2.MediumCount)
    fprintf(fileID, '%d,%.12g,%.12g,%d,%d,%.12g,%.12g,%.12g,%.12g\r\n', ...
        q2.MediumCount(index), q2.TargetPhi(index), q2.ActualPhi(index), ...
        q2.ConductingTrials(index), q2.TotalTrials(index), q2.Probability(index), ...
        q2.WilsonLow(index), q2.WilsonHigh(index), q2.CIHalfWidth(index));
end
fclose(fileID);
end

function writeQ3(q3, path)
fileID = openFile(path);
fprintf(fileID, ['TotalTrials,N90,ActualPhi,ActualPhiPercent,ReportedPhiPercent,' ...
    'BootstrapSamples,BootstrapFiniteRate,N90_BootstrapMedian,N90_CI_Low,' ...
    'N90_CI_High,PhiPercent_BootstrapMedian,PhiPercent_CI_Low,' ...
    'PhiPercent_CI_High\r\n']);
fprintf(fileID, ['%d,%.12g,%.12g,%.12g,%.12g,%d,%.12g,%.12g,' ...
    '%.12g,%.12g,%.12g,%.12g,%.12g\r\n'], ...
    q3.TotalTrials, q3.N90, q3.ActualPhi, q3.ActualPhiPercent, ...
    q3.ReportedPhiPercent, q3.BootstrapSamples, q3.BootstrapFiniteRate, ...
    q3.N90_BootstrapMedian, q3.N90_CI_Low, q3.N90_CI_High, ...
    q3.PhiPercent_BootstrapMedian, q3.PhiPercent_CI_Low, q3.PhiPercent_CI_High);
fclose(fileID);
end

function writeNc(state, cfg, path)
fileID = openFile(path);
fprintf(fileID, 'Trial,Seed,Nc,CriticalPhiIfFinite,PieceCount,GJKCalls,TotalTime\r\n');
for trial = 1:cfg.FormalTrials
    phi = NaN;
    if isfinite(state.Nc(trial))
        phi = state.Nc(trial) * cfg.MediumVolume / cfg.CubeVolume;
    end
    fprintf(fileID, '%d,%d,%.12g,%.12g,%.12g,%.12g,%.12g\r\n', ...
        trial, state.Seed(trial), state.Nc(trial), phi, ...
        state.PieceCount(trial), state.GJKCalls(trial), state.TotalTime(trial));
end
fclose(fileID);
end

function writePerformance(state, path)
names = {'PieceCount','TotalPairs','AABBCandidates','AxisCandidates', ...
    'GJKCalls','TrueEdges','TimeWrap','TimeSAP','TimeAxis','TimeGJK', ...
    'TimeDSU','TotalTime'};
fileID = openFile(path);
fprintf(fileID, 'Metric,Mean,Median,P95,Maximum\r\n');
for index = 1:numel(names)
    values = state.(names{index});
    fprintf(fileID, '%s,%.12g,%.12g,%.12g,%.12g\r\n', names{index}, ...
        mean(values), median(values), percentile95(values), max(values));
end
fclose(fileID);
end

function value = percentile95(values)
values = sort(values(:));
position = 1 + 0.95 * (numel(values) - 1);
lower = floor(position); upper = ceil(position);
value = values(lower) + (position-lower) * (values(upper)-values(lower));
end

function fileID = openFile(path)
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
end
