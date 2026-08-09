function report = generateQ23V3PaperHandoff(result, projectRoot)
%GENERATEQ23V3PAPERHANDOFF Create tables, figures, and writer-facing README.

sourcePaths = formalSourcePaths(projectRoot);
source = loadAndCrossCheckSources(result, sourcePaths);
[fontName, fontRole] = selectChinesePaperFont();
paths = createHandoffDirectories(projectRoot);
names = handoffNames();

writeQ2Table(source.Q2, fullfile(paths.Tables, names.Q2Table));
writeConvergenceTable(source.Convergence, ...
    fullfile(paths.Tables, names.ConvergenceTable));
writeQ3Table(source.Q3, fullfile(paths.Tables, names.Q3Table));
writePerformanceTable(source.Performance, ...
    fullfile(paths.Tables, names.PerformanceTable));

figure6(result, paths, names, fontName, false);
figure6(result, paths, names, fontName, true);
figure7(result, paths, names, fontName);
figure8(result, paths, names, fontName);
figure9(source.Performance, paths, names, fontName);
writeHandoffReadme(result, source, paths, names, fontRole, projectRoot);

requiredFiles = {fullfile(paths.Tables, names.Q2Table), ...
    fullfile(paths.Tables, names.ConvergenceTable), ...
    fullfile(paths.Tables, names.Q3Table), ...
    fullfile(paths.Tables, names.PerformanceTable), ...
    fullfile(paths.Figures, names.Figure6), ...
    fullfile(paths.Figures, names.Figure7), ...
    fullfile(paths.Figures, names.Figure8), paths.Readme};
fileSizes = zeros(numel(requiredFiles), 1);
for index = 1:numel(requiredFiles)
    info = dir(requiredFiles{index});
    if isempty(info) || info(1).bytes <= 0
        error('generateQ23V3PaperHandoff:MissingOutput', ...
            'Required handoff output is missing or empty: %s', requiredFiles{index});
    end
    fileSizes(index) = info(1).bytes;
end

report.CompletedTrials = sum(result.State.CompletedFlag);
report.FormalTrials = result.Config.FormalTrials;
report.V2PrefixVerified = result.V2PrefixVerified;
report.Q2ConductingTrials = source.Q2.ConductingTrials;
report.Q2Probability = source.Q2.Probability;
report.ConvergenceM = source.Convergence.M;
report.ConvergenceProbability = source.Convergence.Probability;
report.N90 = source.Q3.N90;
report.Phi90Percent = source.Q3.ActualPhiPercent;
report.Phi90ReportedPercent = source.Q3.ReportedPhiPercent;
report.N90CI = [source.Q3.N90_CI_Low source.Q3.N90_CI_High];
report.Phi90CI = [source.Q3.Phi_CI_Low source.Q3.Phi_CI_High];
report.FontName = fontName;
report.FontRole = fontRole;
report.Figure6UsesNormalSE = true;
report.MonteCarloExecuted = false;
report.RequiredFiles = requiredFiles;
report.RequiredFileSizes = fileSizes;
report.Paths = paths;
report.Names = names;
end

function paths = formalSourcePaths(projectRoot)
root = fullfile(projectRoot, 'output', 'V3');
paths.Q2 = fullfile(root, 'tables', 'q2_paper_table.csv');
paths.Convergence = fullfile(root, 'tables', ...
    'q2_convergence_phi070_paper.csv');
paths.Q3 = fullfile(root, 'tables', 'q3_paper_table.csv');
paths.Performance = fullfile(root, 'tables', ...
    'formal_performance_summary.csv');
paths.NcSamples = fullfile(root, 'tables', 'formal_nc_samples.csv');
end

function paths = createHandoffDirectories(projectRoot)
paths.Root = fullfile(projectRoot, 'output', 'V3', 'paper_handoff');
paths.Tables = fullfile(paths.Root, 'tables');
paths.Figures = fullfile(paths.Root, 'figures');
paths.Readme = fullfile(paths.Root, 'README.md');
directories = {paths.Root, paths.Tables, paths.Figures};
for index = 1:numel(directories)
    if exist(directories{index}, 'dir') ~= 7
        mkdir(directories{index});
    end
end
end

function names = handoffNames()
names.Q2Table = paperTextV3('handoff_q2_table_file');
names.ConvergenceTable = paperTextV3('handoff_convergence_table_file');
names.Q3Table = paperTextV3('handoff_q3_table_file');
names.PerformanceTable = paperTextV3('handoff_performance_table_file');
names.Figure6 = paperTextV3('handoff_figure6_file');
names.Figure6Wilson = paperTextV3('handoff_figure6_wilson_file');
names.Figure7 = paperTextV3('handoff_figure7_file');
names.Figure8 = paperTextV3('handoff_figure8_file');
names.Figure9 = paperTextV3('handoff_figure9_file');
end

function source = loadAndCrossCheckSources(result, paths)
[q2Headers, q2Data] = readNumericCsv(paths.Q2);
source.Q2.TargetPhiPercent = csvColumn(q2Headers, q2Data, 'TargetPhiPercent');
source.Q2.MediumCount = csvColumn(q2Headers, q2Data, 'MediumCount');
source.Q2.ActualPhiPercent = csvColumn(q2Headers, q2Data, 'ActualPhiPercent');
source.Q2.ConductingTrials = csvColumn(q2Headers, q2Data, 'ConductingTrials');
source.Q2.TotalTrials = csvColumn(q2Headers, q2Data, 'TotalTrials');
source.Q2.Probability = csvColumn(q2Headers, q2Data, 'Probability');
source.Q2.StandardError = csvColumn(q2Headers, q2Data, 'StandardError');
source.Q2.WilsonLow = csvColumn(q2Headers, q2Data, 'WilsonLow');
source.Q2.WilsonHigh = csvColumn(q2Headers, q2Data, 'WilsonHigh');
assertClose(source.Q2.ConductingTrials, result.Q2.ConductingTrials, 'Q2 K');
assertClose(source.Q2.Probability, result.Q2.Probability, 'Q2 probability');
assertClose(source.Q2.StandardError, result.Q2.StandardError, 'Q2 SE');
if numel(source.Q2.MediumCount) ~= 4 || ...
        any(source.Q2.TotalTrials ~= result.Config.FormalTrials)
    error('generateQ23V3PaperHandoff:Q2Shape', ...
        'Formal Q2 source must contain four 5000-Trial rows.');
end

[convHeaders, convData] = readNumericCsv(paths.Convergence);
source.Convergence.M = csvColumn(convHeaders, convData, 'M');
source.Convergence.ConductingTrials = csvColumn( ...
    convHeaders, convData, 'ConductingTrials');
source.Convergence.Probability = csvColumn(convHeaders, convData, 'Probability');
source.Convergence.StandardError = csvColumn( ...
    convHeaders, convData, 'StandardError');
source.Convergence.WilsonLow = csvColumn(convHeaders, convData, 'WilsonLow');
source.Convergence.WilsonHigh = csvColumn(convHeaders, convData, 'WilsonHigh');
requiredM = [100 200 500 1000 1500 2000 5000]';
if ~isequal(source.Convergence.M, requiredM) || ...
        ~isequal(result.ConvergencePaper.M, requiredM)
    error('generateQ23V3PaperHandoff:ConvergenceNodes', ...
        'Paper convergence source must contain exactly seven required M values.');
end
assertClose(source.Convergence.Probability, ...
    result.ConvergencePaper.Probability, 'convergence probability');

[q3Headers, q3Data] = readNumericCsv(paths.Q3);
q3Names = {'N90','ActualPhiPercent','ReportedPhiPercent','BootstrapMedian', ...
    'N90_CI_Low','N90_CI_High','PhiBootstrapMedian','Phi_CI_Low', ...
    'Phi_CI_High','BootstrapFiniteRate','BootstrapSamples'};
for index = 1:numel(q3Names)
    source.Q3.(q3Names{index}) = csvColumn(q3Headers, q3Data, q3Names{index});
end
assertClose(source.Q3.N90, result.Q3.N90, 'Q3 N90');
assertClose(source.Q3.ActualPhiPercent, result.Q3.ActualPhiPercent, 'Q3 phi90');
assertClose(source.Q3.Phi_CI_Low, result.Q3.Phi_CI_Low, 'Q3 phi CI low');
assertClose(source.Q3.Phi_CI_High, result.Q3.Phi_CI_High, 'Q3 phi CI high');

[sampleHeaders, sampleData] = readNumericCsv(paths.NcSamples);
sampleTrials = csvColumn(sampleHeaders, sampleData, 'Trial');
sampleSeeds = csvColumn(sampleHeaders, sampleData, 'Seed');
sampleNc = csvColumn(sampleHeaders, sampleData, 'Nc');
if ~isequal(sampleTrials, result.State.TrialIndex) || ...
        ~isequal(sampleSeeds, result.State.Seed) || ...
        ~isequaln(sampleNc, result.State.Nc)
    error('generateQ23V3PaperHandoff:NcSampleMismatch', ...
        'formal_nc_samples.csv differs from the frozen MAT state.');
end

source.Performance = readPerformanceCsv(paths.Performance);
requiredMetrics = {'PieceCount','TotalPairs','AABBCandidates', ...
    'AxisCandidates','GJKCalls','TrueEdges','TotalTime'};
selectedMeans = zeros(numel(requiredMetrics), 1);
for index = 1:numel(requiredMetrics)
    position = find(strcmp(source.Performance.Metric, requiredMetrics{index}), 1);
    if isempty(position)
        error('generateQ23V3PaperHandoff:MissingPerformanceMetric', ...
            'Missing performance metric %s.', requiredMetrics{index});
    end
    selectedMeans(index) = source.Performance.Mean(position);
    assertClose(selectedMeans(index), mean(result.State.(requiredMetrics{index})), ...
        ['performance ' requiredMetrics{index}]);
end
source.Performance.Metric = requiredMetrics(:);
source.Performance.Mean = selectedMeans;
end

function [headers, data] = readNumericCsv(path)
fileID = fopen(path, 'r');
if fileID < 0, error('Cannot read %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
headerLine = fgetl(fileID);
if ~ischar(headerLine), error('Empty CSV: %s.', path); end
headers = strsplit(headerLine, ',');
format = repmat('%f', 1, numel(headers));
cells = textscan(fileID, format, 'Delimiter', ',', 'CollectOutput', true);
data = cells{1};
end

function values = csvColumn(headers, data, name)
position = find(strcmp(headers, name), 1);
if isempty(position)
    error('generateQ23V3PaperHandoff:MissingColumn', ...
        'Missing formal CSV column %s.', name);
end
values = data(:, position);
end

function performance = readPerformanceCsv(path)
fileID = fopen(path, 'r');
if fileID < 0, error('Cannot read %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fgetl(fileID);
cells = textscan(fileID, '%s%f%f%f%f', 'Delimiter', ',');
performance.Metric = cells{1};
performance.Mean = cells{2};
end

function assertClose(actual, expected, label)
actual = actual(:); expected = expected(:);
if numel(actual) ~= numel(expected) || ...
        any(abs(actual-expected) > 1e-8*max(1, abs(expected)))
    error('generateQ23V3PaperHandoff:SourceMismatch', ...
        'Frozen MAT/CSV mismatch for %s.', label);
end
end

function writeQ2Table(q2, path)
fileID = openOutput(path);
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, ['TargetPhiPercent,MediumCount,ActualPhiPercent,' ...
    'ConductingTrials,TotalTrials,Probability,ProbabilityPercent,' ...
    'StandardError,StandardErrorPercent,Error1_96SE,Error1_96SEPercent,' ...
    'Wilson95Low,Wilson95High,Wilson95LowPercent,Wilson95HighPercent\r\n']);
for index = 1:numel(q2.MediumCount)
    fprintf(fileID, ['%.12g,%d,%.12g,%d,%d,%.12g,%.12g,%.12g,' ...
        '%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g\r\n'], ...
        q2.TargetPhiPercent(index), q2.MediumCount(index), ...
        q2.ActualPhiPercent(index), q2.ConductingTrials(index), ...
        q2.TotalTrials(index), q2.Probability(index), ...
        100*q2.Probability(index), q2.StandardError(index), ...
        100*q2.StandardError(index), 1.96*q2.StandardError(index), ...
        196*q2.StandardError(index), q2.WilsonLow(index), ...
        q2.WilsonHigh(index), 100*q2.WilsonLow(index), ...
        100*q2.WilsonHigh(index));
end
end

function writeConvergenceTable(convergence, path)
fileID = openOutput(path);
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, ['M,ConductingTrials,Probability,ProbabilityPercent,' ...
    'StandardError,StandardErrorPercent,Error1_96SE,Error1_96SEPercent,' ...
    'Wilson95Low,Wilson95High,Wilson95LowPercent,Wilson95HighPercent\r\n']);
for index = 1:numel(convergence.M)
    fprintf(fileID, ['%d,%d,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g,' ...
        '%.12g,%.12g,%.12g,%.12g\r\n'], convergence.M(index), ...
        convergence.ConductingTrials(index), convergence.Probability(index), ...
        100*convergence.Probability(index), convergence.StandardError(index), ...
        100*convergence.StandardError(index), ...
        1.96*convergence.StandardError(index), ...
        196*convergence.StandardError(index), convergence.WilsonLow(index), ...
        convergence.WilsonHigh(index), 100*convergence.WilsonLow(index), ...
        100*convergence.WilsonHigh(index));
end
end

function writeQ3Table(q3, path)
fileID = openOutput(path);
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, ['N90,ActualPhiPercent,ReportedPhiPercent,BootstrapMedian,' ...
    'N90_CI_Low,N90_CI_High,PhiBootstrapMedian,Phi_CI_Low,Phi_CI_High,' ...
    'BootstrapSamples,BootstrapFiniteRate\r\n']);
fprintf(fileID, ['%d,%.12g,%.12g,%d,%d,%d,%.12g,%.12g,%.12g,%d,' ...
    '%.12g\r\n'], q3.N90, q3.ActualPhiPercent, q3.ReportedPhiPercent, ...
    q3.BootstrapMedian, q3.N90_CI_Low, q3.N90_CI_High, ...
    q3.PhiBootstrapMedian, q3.Phi_CI_Low, q3.Phi_CI_High, ...
    q3.BootstrapSamples, q3.BootstrapFiniteRate);
end

function writePerformanceTable(performance, path)
fileID = openOutput(path);
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, 'Metric,Mean\r\n');
for index = 1:numel(performance.Metric)
    fprintf(fileID, '%s,%.12g\r\n', performance.Metric{index}, ...
        performance.Mean(index));
end
end

function fileID = openOutput(path)
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
end

function figure6(result, paths, names, fontName, useWilson)
h = makeFigure();
x = result.Q2.TargetPhiPercent;
y = 100 * result.Q2.Probability;
if useWilson
    lower = 100 * (result.Q2.Probability-result.Q2.WilsonLow);
    upper = 100 * (result.Q2.WilsonHigh-result.Q2.Probability);
    errorbar(x, y, lower, upper, 'o-', 'LineWidth', 1.6, ...
        'MarkerSize', 7, 'MarkerFaceColor', [0.1 0.45 0.75]);
    outputName = names.Figure6Wilson;
else
    errorPercent = 1.96 * result.Q2.StandardError * 100;
    errorbar(x, y, errorPercent, errorPercent, 'o-', 'LineWidth', 1.6, ...
        'MarkerSize', 7, 'MarkerFaceColor', [0.1 0.45 0.75]);
    outputName = names.Figure6;
end
formatAxes(fontName);
setText(title(paperTextV3('q2_title')), fontName, 14);
setText(xlabel(paperTextV3('phi_design_x')), fontName, 12);
setText(ylabel(paperTextV3('probability_percent_y')), fontName, 12);
xlim([0 1.2]); ylim([0 100]);
set(gca, 'XTick', 0:0.2:1.2, 'YTick', 0:20:100);
grid on;
saveAndClose(h, fullfile(paths.Figures, outputName));
end

function figure7(result, paths, names, fontName)
h = makeFigure();
m = result.ConvergencePaper.M(:);
p = 100 * result.ConvergencePaper.Probability(:);
plot(m, p, 'o-', 'LineWidth', 1.6, 'MarkerSize', 7, ...
    'MarkerFaceColor', [0.1 0.45 0.75]); hold on;
finalP = p(end);
plot([min(m) max(m)], [finalP finalP], '--', 'LineWidth', 1.3);
label = [paperTextV3('final_estimate_approx') sprintf(' %.2f%%', finalP)];
labelHandle = text(3200, finalP+0.5, label);
setText(labelHandle, fontName, 10);
hold off;
formatAxes(fontName);
setText(title(paperTextV3('conv_title')), fontName, 14);
setText(xlabel(paperTextV3('simulation_x')), fontName, 12);
setText(ylabel(paperTextV3('probability_percent_y')), fontName, 12);
set(gca, 'XTick', m, 'YTick', 40:2:52);
set(gca, 'XTickLabelRotation', 45);
xlim([0 5200]); ylim([40 52]); grid on;
legendHandle = legend({paperTextV3('cumulative_mc'), ...
    paperTextV3('final_5000_estimate')}, 'Location', 'best');
setText(legendHandle, fontName, 10);
saveAndClose(h, fullfile(paths.Figures, names.Figure7));
end

function figure8(result, paths, names, fontName)
h = makeFigure();
count = (1:result.Config.Nmax)';
x = 100 * count * result.Config.MediumVolume / result.Config.CubeVolume;
y = 100 * result.EmpiricalCDF(:);
low = result.Q3.Phi_CI_Low;
high = result.Q3.Phi_CI_High;
hold on;
try
    bandHandle = patch([low high high low], [0 0 100 100], ...
        [0.85 0.88 1.0], 'FaceAlpha', 0.28, 'EdgeColor', 'none');
catch
    bandHandle = plot([low low], [0 100], ':', 'LineWidth', 1.2);
    plot([high high], [0 100], ':', 'LineWidth', 1.2);
end
cdfHandle = plot(x, y, '-', 'LineWidth', 1.7);
targetHandle = plot([0 1.05], [90 90], '--', 'LineWidth', 1.2);
phi = result.Q3.ActualPhiPercent;
phiHandle = plot([phi phi], [0 100], '-', 'LineWidth', 1.4);
label = [paperTextV3('critical_phi_approx') sprintf(' %.2f%%', phi)];
labelHandle = text(phi+0.01, 82, label);
setText(labelHandle, fontName, 10);
hold off;
formatAxes(fontName);
setText(title(paperTextV3('q3_handoff_title')), fontName, 14);
setText(xlabel(paperTextV3('phi_design_x')), fontName, 12);
setText(ylabel(paperTextV3('probability_percent_y')), fontName, 12);
xlim([0 1.05]); ylim([0 100]);
set(gca, 'XTick', 0:0.1:1.0, 'YTick', 0:10:100);
grid on;
legendHandle = legend([cdfHandle targetHandle phiHandle bandHandle], ...
    {paperTextV3('empirical_probability'), ...
    paperTextV3('target_90_probability'), paperTextV3('critical_filling'), ...
    paperTextV3('bootstrap_ci')}, 'Location', 'northwest');
setText(legendHandle, fontName, 10);
saveAndClose(h, fullfile(paths.Figures, names.Figure8));
end

function figure9(performance, paths, names, fontName)
h = makeFigure();
metrics = {'TotalPairs','AABBCandidates','AxisCandidates','GJKCalls','TrueEdges'};
values = zeros(size(metrics));
for index = 1:numel(metrics)
    position = find(strcmp(performance.Metric, metrics{index}), 1);
    values(index) = performance.Mean(position);
end
bar(values, 0.65); set(gca, 'YScale', 'log');
formatAxes(fontName);
setText(title(paperTextV3('filter_title')), fontName, 14);
setText(ylabel(paperTextV3('mean_count_y')), fontName, 12);
labels = {paperTextV3('pair_theoretical'), paperTextV3('sap_candidates'), ...
    paperTextV3('axis_candidates'), paperTextV3('gjk_label'), ...
    paperTextV3('true_edges')};
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels);
grid on;
saveAndClose(h, fullfile(paths.Figures, names.Figure9));
end

function h = makeFigure()
h = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 650]);
set(h, 'PaperPositionMode', 'auto');
end

function formatAxes(fontName)
set(gca, 'FontName', fontName, 'FontSize', 11, 'Color', 'w', ...
    'LineWidth', 1, 'TickLabelInterpreter', 'none');
box on;
end

function setText(handle, fontName, fontSize)
set(handle, 'FontName', fontName, 'FontSize', fontSize, 'Interpreter', 'none');
end

function saveAndClose(h, path)
print(h, path, '-dpng', '-r300');
close(h);
drawnow;
end

function writeHandoffReadme(result, source, paths, names, fontRole, projectRoot)
templatePath = fullfile(projectRoot, 'docs', ...
    'paper_handoff_README_template.md');
text = readUtf8(templatePath);
q2Rows = '';
for index = 1:numel(source.Q2.MediumCount)
    row = sprintf(['| %.2f | %d | %.5f | %d/%d | %.2f | %.3f | ' ...
        '[%.3f, %.3f] |\n'], source.Q2.TargetPhiPercent(index), ...
        source.Q2.MediumCount(index), source.Q2.ActualPhiPercent(index), ...
        source.Q2.ConductingTrials(index), source.Q2.TotalTrials(index), ...
        100*source.Q2.Probability(index), 100*source.Q2.StandardError(index), ...
        100*source.Q2.WilsonLow(index), 100*source.Q2.WilsonHigh(index));
    q2Rows = [q2Rows row]; %#ok<AGROW>
end
convergenceRows = '';
for index = 1:numel(source.Convergence.M)
    row = sprintf('| %d | %d | %.2f | %.3f | [%.3f, %.3f] |\n', ...
        source.Convergence.M(index), source.Convergence.ConductingTrials(index), ...
        100*source.Convergence.Probability(index), ...
        100*source.Convergence.StandardError(index), ...
        100*source.Convergence.WilsonLow(index), ...
        100*source.Convergence.WilsonHigh(index));
    convergenceRows = [convergenceRows row]; %#ok<AGROW>
end
replacements = { ...
    '{{Q2_ROWS}}', q2Rows; ...
    '{{CONVERGENCE_ROWS}}', convergenceRows; ...
    '{{N90}}', sprintf('%d', source.Q3.N90); ...
    '{{PHI90}}', sprintf('%.8f', source.Q3.ActualPhiPercent); ...
    '{{PHI90_REPORTED}}', sprintf('%.2f', source.Q3.ReportedPhiPercent); ...
    '{{N90_LOW}}', sprintf('%d', source.Q3.N90_CI_Low); ...
    '{{N90_HIGH}}', sprintf('%d', source.Q3.N90_CI_High); ...
    '{{PHI_LOW}}', sprintf('%.5f', source.Q3.Phi_CI_Low); ...
    '{{PHI_HIGH}}', sprintf('%.5f', source.Q3.Phi_CI_High); ...
    '{{BOOTSTRAP_SAMPLES}}', sprintf('%d', source.Q3.BootstrapSamples); ...
    '{{FINITE_RATE}}', sprintf('%.4f', source.Q3.BootstrapFiniteRate); ...
    '{{FINAL_PROBABILITY}}', sprintf('%.2f', ...
        100*source.Convergence.Probability(end)); ...
    '{{PAIR_MEAN}}', metricMean(source.Performance, 'TotalPairs'); ...
    '{{SAP_MEAN}}', metricMean(source.Performance, 'AABBCandidates'); ...
    '{{AXIS_MEAN}}', metricMean(source.Performance, 'AxisCandidates'); ...
    '{{GJK_MEAN}}', metricMean(source.Performance, 'GJKCalls'); ...
    '{{TRUE_EDGE_MEAN}}', metricMean(source.Performance, 'TrueEdges'); ...
    '{{FONT_ROLE}}', fontRole; ...
    '{{FIGURE6}}', names.Figure6; ...
    '{{FIGURE7}}', names.Figure7; ...
    '{{FIGURE8}}', names.Figure8; ...
    '{{Q2_TABLE}}', names.Q2Table; ...
    '{{CONVERGENCE_TABLE}}', names.ConvergenceTable; ...
    '{{Q3_TABLE}}', names.Q3Table; ...
    '{{PERFORMANCE_TABLE}}', names.PerformanceTable};
for index = 1:size(replacements, 1)
    text = strrep(text, replacements{index, 1}, replacements{index, 2});
end
if ~isempty(strfind(text, '{{')) %#ok<STREMP>
    error('generateQ23V3PaperHandoff:ReadmePlaceholder', ...
        'README template contains an unresolved placeholder.');
end
writeUtf8(paths.Readme, text);
if result.Config.FormalTrials ~= 5000
    error('generateQ23V3PaperHandoff:ReadmeSource', ...
        'README source is not the frozen 5000-Trial result.');
end
end

function value = metricMean(performance, name)
position = find(strcmp(performance.Metric, name), 1);
value = sprintf('%.2f', performance.Mean(position));
end

function text = readUtf8(path)
fileID = fopen(path, 'r');
if fileID < 0, error('Cannot read %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
bytes = fread(fileID, Inf, '*uint8')';
text = native2unicode(bytes, 'UTF-8');
end

function writeUtf8(path, text)
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
bytes = unicode2native(text, 'UTF-8');
fwrite(fileID, bytes, 'uint8');
end
