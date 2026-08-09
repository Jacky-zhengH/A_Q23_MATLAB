function result = finalizeQ23V3Results(state, cfg, paths, projectRoot)
%FINALIZEQ23V3RESULTS Produce 5000-Trial paper tables and formal MAT.

validateFormalState(state, cfg);
v2Result = loadAndValidateV2FormalResult(projectRoot);
validateV3PrefixAgainstV2(state, v2Result.State);
nc = state.Nc(:);
trialCount = cfg.FormalTrials;

q2 = summarizeQ2(nc, trialCount, cfg);
convergenceFull = summarizeConvergence(nc, cfg.ConvergenceFullM, cfg);
convergencePaper = summarizeConvergence(nc, cfg.ConvergencePaperM, cfg);

cdfValues = zeros(cfg.Nmax, 1);
for count = 1:cfg.Nmax
    cdfValues(count) = mean(nc <= count);
end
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
bootstrap = applyDiscreteBootstrapSummary(bootstrap, cfg);
q3.N90 = n90;
q3.ActualPhi = actualPhi;
q3.ActualPhiPercent = actualPhiPercent;
q3.ReportedPhiPercent = reportedPhiPercent;
q3.BootstrapSamples = cfg.BootstrapSamples;
q3.BootstrapMedian = bootstrap.N90Median;
q3.N90_CI_Low = bootstrap.N90Low;
q3.N90_CI_High = bootstrap.N90High;
q3.PhiBootstrapMedian = bootstrap.PhiPercentMedian;
q3.Phi_CI_Low = bootstrap.PhiPercentLow;
q3.Phi_CI_High = bootstrap.PhiPercentHigh;
q3.BootstrapFiniteRate = bootstrap.FiniteRate;

writeQ2Formal(q2, fullfile(paths.Tables, 'q2_formal_probability.csv'));
writeQ2Paper(q2, fullfile(paths.Tables, 'q2_paper_table.csv'));
writeConvergence(convergenceFull, fullfile(paths.Tables, ...
    'q2_convergence_phi070_full.csv'));
writeConvergence(convergencePaper, fullfile(paths.Tables, ...
    'q2_convergence_phi070_paper.csv'));
writeQ3Paper(q3, fullfile(paths.Tables, 'q3_paper_table.csv'));
writeNcSamples(state, cfg, fullfile(paths.Tables, 'formal_nc_samples.csv'));
writePerformance(state, fullfile(paths.Tables, 'formal_performance_summary.csv'));

result.Config = cfg;
result.State = state;
result.Q2 = q2;
result.Q3 = q3;
result.ConvergenceFull = convergenceFull;
result.ConvergencePaper = convergencePaper;
result.EmpiricalCDF = cdfValues;
result.Bootstrap = bootstrap;
result.V2PrefixVerified = true;
result.InfNcCount = sum(isinf(nc));
result.ErrorTrialCount = sum(~cellfun('isempty', state.ErrorCode));
result.RetriedTrialCount = sum(state.RetryCount > 0);
save(fullfile(paths.Root, 'q23_v3_formal_results.mat'), 'result', '-v7');
end

function bootstrap = applyDiscreteBootstrapSummary(bootstrap, cfg)
% Keep every reported critical count on the physical integer-count grid.
samples = sort(bootstrap.N90Samples(:));
sampleCount = numel(samples);
bootstrap.PercentileMethod = 'nearest-rank discrete order statistic';
bootstrap.N90Median = samples(max(1, ceil(0.50 * sampleCount)));
bootstrap.N90Low = samples(max(1, ceil(0.025 * sampleCount)));
bootstrap.N90High = samples(max(1, ceil(0.975 * sampleCount)));
scale = 100 * cfg.MediumVolume / cfg.CubeVolume;
bootstrap.PhiPercentMedian = scale * bootstrap.N90Median;
bootstrap.PhiPercentLow = scale * bootstrap.N90Low;
bootstrap.PhiPercentHigh = scale * bootstrap.N90High;
end

function q2 = summarizeQ2(nc, trialCount, cfg)
count = numel(cfg.TargetCounts);
q2.MediumCount = cfg.TargetCounts(:);
q2.TargetPhi = cfg.TargetPhi(:);
q2.TargetPhiPercent = 100 * q2.TargetPhi;
q2.ActualPhi = cfg.TargetActualPhi(:);
q2.ActualPhiPercent = 100 * q2.ActualPhi;
q2.ConductingTrials = zeros(count, 1);
q2.TotalTrials = repmat(trialCount, count, 1);
q2.Probability = zeros(count, 1);
q2.StandardError = zeros(count, 1);
q2.WilsonLow = zeros(count, 1);
q2.WilsonHigh = zeros(count, 1);
for index = 1:count
    q2.ConductingTrials(index) = sum(nc <= q2.MediumCount(index));
    q2.Probability(index) = q2.ConductingTrials(index) / trialCount;
    q2.StandardError(index) = sqrt(q2.Probability(index) * ...
        (1-q2.Probability(index)) / trialCount);
    interval = wilsonInterval(q2.ConductingTrials(index), trialCount, cfg.WilsonZ);
    q2.WilsonLow(index) = interval(1);
    q2.WilsonHigh(index) = interval(2);
end
if any(diff(q2.ConductingTrials) < 0) || any(diff(q2.Probability) < 0)
    error('finalizeQ23V3Results:Q2Monotonicity', 'Q2 results are not monotone.');
end
end

function summary = summarizeConvergence(nc, sampleSizes, cfg)
count = numel(sampleSizes);
summary.M = sampleSizes(:);
summary.MediumCount = repmat(495, count, 1);
summary.TargetPhiPercent = repmat(0.70, count, 1);
summary.ActualPhiPercent = repmat(100 * 495 * cfg.MediumVolume / ...
    cfg.CubeVolume, count, 1);
summary.ConductingTrials = zeros(count, 1);
summary.Probability = zeros(count, 1);
summary.StandardError = zeros(count, 1);
summary.WilsonLow = zeros(count, 1);
summary.WilsonHigh = zeros(count, 1);
for index = 1:count
    m = summary.M(index);
    summary.ConductingTrials(index) = sum(nc(1:m) <= 495);
    summary.Probability(index) = summary.ConductingTrials(index) / m;
    summary.StandardError(index) = sqrt(summary.Probability(index) * ...
        (1-summary.Probability(index)) / m);
    interval = wilsonInterval(summary.ConductingTrials(index), m, cfg.WilsonZ);
    summary.WilsonLow(index) = interval(1);
    summary.WilsonHigh(index) = interval(2);
end
end

function writeQ2Formal(q2, path)
fileID = openFile(path);
fprintf(fileID, ['MediumCount,TargetPhi,ActualPhi,ConductingTrials,TotalTrials,' ...
    'Probability,StandardError,WilsonLow,WilsonHigh\r\n']);
for index = 1:numel(q2.MediumCount)
    fprintf(fileID, '%d,%.12g,%.12g,%d,%d,%.12g,%.12g,%.12g,%.12g\r\n', ...
        q2.MediumCount(index), q2.TargetPhi(index), q2.ActualPhi(index), ...
        q2.ConductingTrials(index), q2.TotalTrials(index), q2.Probability(index), ...
        q2.StandardError(index), q2.WilsonLow(index), q2.WilsonHigh(index));
end
fclose(fileID);
end

function writeQ2Paper(q2, path)
fileID = openFile(path);
fprintf(fileID, ['TargetPhiPercent,MediumCount,ActualPhiPercent,ConductingTrials,' ...
    'TotalTrials,Probability,ProbabilityPercent,StandardError,' ...
    'StandardErrorPercent,WilsonLow,WilsonHigh,WilsonLowPercent,' ...
    'WilsonHighPercent\r\n']);
for index = 1:numel(q2.MediumCount)
    fprintf(fileID, ['%.12g,%d,%.12g,%d,%d,%.12g,%.12g,%.12g,' ...
        '%.12g,%.12g,%.12g,%.12g,%.12g\r\n'], ...
        q2.TargetPhiPercent(index), q2.MediumCount(index), ...
        q2.ActualPhiPercent(index), q2.ConductingTrials(index), ...
        q2.TotalTrials(index), q2.Probability(index), 100*q2.Probability(index), ...
        q2.StandardError(index), 100*q2.StandardError(index), ...
        q2.WilsonLow(index), q2.WilsonHigh(index), ...
        100*q2.WilsonLow(index), 100*q2.WilsonHigh(index));
end
fclose(fileID);
end

function writeConvergence(summary, path)
fileID = openFile(path);
fprintf(fileID, ['M,MediumCount,TargetPhiPercent,ActualPhiPercent,' ...
    'ConductingTrials,Probability,ProbabilityPercent,StandardError,' ...
    'WilsonLow,WilsonHigh\r\n']);
for index = 1:numel(summary.M)
    fprintf(fileID, '%d,%d,%.12g,%.12g,%d,%.12g,%.12g,%.12g,%.12g,%.12g\r\n', ...
        summary.M(index), summary.MediumCount(index), ...
        summary.TargetPhiPercent(index), summary.ActualPhiPercent(index), ...
        summary.ConductingTrials(index), summary.Probability(index), ...
        100*summary.Probability(index), summary.StandardError(index), ...
        summary.WilsonLow(index), summary.WilsonHigh(index));
end
fclose(fileID);
end

function writeQ3Paper(q3, path)
fileID = openFile(path);
fprintf(fileID, ['N90,ActualPhiPercent,ReportedPhiPercent,BootstrapMedian,' ...
    'N90_CI_Low,N90_CI_High,PhiBootstrapMedian,Phi_CI_Low,Phi_CI_High,' ...
    'BootstrapFiniteRate,BootstrapSamples\r\n']);
fprintf(fileID, '%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%d\r\n', ...
    q3.N90, q3.ActualPhiPercent, q3.ReportedPhiPercent, q3.BootstrapMedian, ...
    q3.N90_CI_Low, q3.N90_CI_High, q3.PhiBootstrapMedian, q3.Phi_CI_Low, ...
    q3.Phi_CI_High, q3.BootstrapFiniteRate, q3.BootstrapSamples);
fclose(fileID);
end

function writeNcSamples(state, cfg, path)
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
    values = sort(state.(names{index})(:));
    position = 1 + 0.95 * (numel(values)-1);
    lower = floor(position); upper = ceil(position);
    p95 = values(lower) + (position-lower) * (values(upper)-values(lower));
    fprintf(fileID, '%s,%.12g,%.12g,%.12g,%.12g\r\n', names{index}, ...
        mean(values), median(values), p95, max(values));
end
fclose(fileID);
end

function fileID = openFile(path)
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
end
