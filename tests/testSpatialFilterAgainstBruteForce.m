function [passed, lines, validation] = testSpatialFilterAgainstBruteForce(cfg)
%TESTSPATIALFILTERAGAINSTBRUTEFORCE Twenty random exact edge-set comparisons.

sampleCount = cfg.BruteForceSamples;
validation = repmat(struct('Sample', 0, 'Seed', 0, 'MediumCount', 0, ...
    'PieceCount', 0, 'FastEdges', 0, 'BruteEdges', 0, ...
    'MissingEdges', 0, 'ExtraEdges', 0, 'NcFast', Inf, 'NcBrute', Inf, ...
    'Passed', false), sampleCount, 1);
passed = true;
lines = cell(0, 1);

for sample = 1:sampleCount
    seed = cfg.BaseSeed + 700000 + sample;
    span = cfg.BruteForceMaximumMedia - cfg.BruteForceMinimumMedia + 1;
    mediumCount = cfg.BruteForceMinimumMedia + mod(sample * 17, span);
    localCfg = cfg;
    localCfg.Nmax = mediumCount;
    rng(seed, 'twister');
    media = generateRandomMedia(mediumCount, localCfg);
    pieces = wrapMediaToPieces(media, localCfg);
    fast = buildFastGeometryEdges(pieces, localCfg);
    brute = bruteForceGeometryEdges(pieces, localCfg);
    fastSet = sortrows(fast.Edges);
    bruteSet = sortrows(brute.Edges);
    missing = setdiff(bruteSet, fastSet, 'rows');
    extra = setdiff(fastSet, bruteSet, 'rows');

    fastGraph = buildActivatedEdges(pieces, fast.Edges, localCfg);
    bruteGraph = buildActivatedEdges(pieces, brute.Edges, localCfg);
    ncFast = findFirstPercolationCount(fastGraph.NodeCount, fastGraph.LeftNode, ...
        fastGraph.RightNode, fastGraph.Edges, fastGraph.ActivationCount, mediumCount);
    ncBrute = findFirstPercolationCount(bruteGraph.NodeCount, bruteGraph.LeftNode, ...
        bruteGraph.RightNode, bruteGraph.Edges, bruteGraph.ActivationCount, mediumCount);
    ok = isempty(missing) && isempty(extra) && isequal(ncFast, ncBrute);
    passed = passed && ok;

    validation(sample).Sample = sample;
    validation(sample).Seed = seed;
    validation(sample).MediumCount = mediumCount;
    validation(sample).PieceCount = numel(pieces.MediumID);
    validation(sample).FastEdges = size(fastSet, 1);
    validation(sample).BruteEdges = size(bruteSet, 1);
    validation(sample).MissingEdges = size(missing, 1);
    validation(sample).ExtraEdges = size(extra, 1);
    validation(sample).NcFast = ncFast;
    validation(sample).NcBrute = ncBrute;
    validation(sample).Passed = ok;
    lines{end + 1, 1} = sprintf( ...
        'Spatial sample=%02d media=%d pieces=%d edges=%d missing=%d extra=%d NcMatch=%d PASS=%d', ...
        sample, mediumCount, numel(pieces.MediumID), size(bruteSet, 1), ...
        size(missing, 1), size(extra, 1), isequal(ncFast, ncBrute), ok); %#ok<AGROW>
end
end
