function [passed, lines, validation] = ...
        testSpatialFilterAgainstBruteForceExtended(cfg, outputPath)
%TESTSPATIALFILTERAGAINSTBRUTEFORCEEXTENDED Critical and full-scale cases.

caseCount = numel(cfg.ExtendedSeeds);
template = struct('Case', '', 'Seed', 0, 'MediumCount', 0, ...
    'PieceCount', 0, 'FastEdges', 0, 'BruteEdges', 0, ...
    'MissingEdges', 0, 'ExtraEdges', 0, 'NcFast', Inf, ...
    'NcBrute', Inf, 'FastTime', 0, 'BruteTime', 0, 'Passed', false);
validation = repmat(template, caseCount, 1);
passed = true;
lines = cell(0, 1);

for caseIndex = 1:caseCount
    localCfg = cfg;
    localCfg.Nmax = cfg.ExtendedMediumCounts(caseIndex);
    seed = cfg.ExtendedSeeds(caseIndex);
    rng(seed, 'twister');
    media = generateRandomMedia(localCfg.Nmax, localCfg);
    pieces = wrapMediaToPieces(media, localCfg);

    timerValue = tic;
    fast = buildFastGeometryEdges(pieces, localCfg);
    fastTime = toc(timerValue);
    timerValue = tic;
    brute = bruteForceGeometryEdges(pieces, localCfg);
    bruteTime = toc(timerValue);

    fastSet = sortrows(fast.Edges);
    bruteSet = sortrows(brute.Edges);
    missing = setdiff(bruteSet, fastSet, 'rows');
    extra = setdiff(fastSet, bruteSet, 'rows');
    fastGraph = buildActivatedEdges(pieces, fast.Edges, localCfg);
    bruteGraph = buildActivatedEdges(pieces, brute.Edges, localCfg);
    ncFast = findFirstPercolationCount(fastGraph.NodeCount, fastGraph.LeftNode, ...
        fastGraph.RightNode, fastGraph.Edges, fastGraph.ActivationCount, localCfg.Nmax);
    ncBrute = findFirstPercolationCount(bruteGraph.NodeCount, bruteGraph.LeftNode, ...
        bruteGraph.RightNode, bruteGraph.Edges, bruteGraph.ActivationCount, localCfg.Nmax);
    ok = isempty(missing) && isempty(extra) && isequal(ncFast, ncBrute) && isfinite(ncFast);
    passed = passed && ok;

    if caseIndex == caseCount
        caseName = 'FULL_707';
    else
        caseName = sprintf('CRITICAL_%d', localCfg.Nmax);
    end
    validation(caseIndex).Case = caseName;
    validation(caseIndex).Seed = seed;
    validation(caseIndex).MediumCount = localCfg.Nmax;
    validation(caseIndex).PieceCount = numel(pieces.MediumID);
    validation(caseIndex).FastEdges = size(fastSet, 1);
    validation(caseIndex).BruteEdges = size(bruteSet, 1);
    validation(caseIndex).MissingEdges = size(missing, 1);
    validation(caseIndex).ExtraEdges = size(extra, 1);
    validation(caseIndex).NcFast = ncFast;
    validation(caseIndex).NcBrute = ncBrute;
    validation(caseIndex).FastTime = fastTime;
    validation(caseIndex).BruteTime = bruteTime;
    validation(caseIndex).Passed = ok;
    lines{end + 1, 1} = sprintf( ...
        '%s seed=%d media=%d pieces=%d edges=%d missing=%d extra=%d NcFast=%g NcBrute=%g Fast=%.3fs Brute=%.3fs PASS=%d', ...
        caseName, seed, localCfg.Nmax, numel(pieces.MediumID), ...
        size(bruteSet, 1), size(missing, 1), size(extra, 1), ...
        ncFast, ncBrute, fastTime, bruteTime, ok); %#ok<AGROW>
    clear media pieces fast brute fastGraph bruteGraph;
end

writeValidationCsv(validation, outputPath);
end

function writeValidationCsv(validation, outputPath)
fileID = fopen(outputPath, 'w');
if fileID < 0, error('Cannot write %s.', outputPath); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, ['Case,Seed,MediumCount,PieceCount,FastEdges,BruteEdges,' ...
    'MissingEdges,ExtraEdges,NcFast,NcBrute,FastTime,BruteTime,Passed\r\n']);
for index = 1:numel(validation)
    item = validation(index);
    fprintf(fileID, '%s,%d,%d,%d,%d,%d,%d,%d,%.12g,%.12g,%.12g,%.12g,%d\r\n', ...
        item.Case, item.Seed, item.MediumCount, item.PieceCount, ...
        item.FastEdges, item.BruteEdges, item.MissingEdges, item.ExtraEdges, ...
        item.NcFast, item.NcBrute, item.FastTime, item.BruteTime, item.Passed);
end
end
