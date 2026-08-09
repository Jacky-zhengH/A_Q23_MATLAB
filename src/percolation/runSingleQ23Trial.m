function result = runSingleQ23Trial(seed, cfg, useBruteForce)
%RUNSINGLEQ23TRIAL Generate, construct and activate one nested realization.

if nargin < 3
    useBruteForce = false;
end
totalTimer = tic;
rng(seed, 'twister');

timerValue = tic;
media = generateRandomMedia(cfg.Nmax, cfg);
result.TimeGenerate = toc(timerValue);

timerValue = tic;
pieces = wrapMediaToPieces(media, cfg);
result.TimeWrap = toc(timerValue);

if useBruteForce
    spatial = bruteForceGeometryEdges(pieces, cfg);
    result.TimeSAP = 0;
    result.TimeAxis = NaN;
    result.TimeGJK = NaN;
    result.AABBCandidates = spatial.TotalPossiblePairs;
else
    spatial = buildFastGeometryEdges(pieces, cfg);
    result.TimeSAP = spatial.TimeSAP;
    result.TimeAxis = spatial.TimeAxis;
    result.TimeGJK = spatial.TimeGJK;
    result.AABBCandidates = spatial.AABBCandidates;
end

timerValue = tic;
graph = buildActivatedEdges(pieces, spatial.Edges, cfg);
result.TimeElectrode = toc(timerValue);

timerValue = tic;
result.Nc = findFirstPercolationCount(graph.NodeCount, graph.LeftNode, ...
    graph.RightNode, graph.Edges, graph.ActivationCount, cfg.Nmax);
result.TimeDSU = toc(timerValue);

result.Seed = seed;
result.MediumCount = cfg.Nmax;
result.PieceCount = numel(pieces.MediumID);
result.TotalPossiblePairs = spatial.TotalPossiblePairs;
result.AxisCandidates = spatial.AxisCandidates;
result.GJKCalls = spatial.GJKCalls;
result.TrueEdges = spatial.TrueGeometryEdges;
result.LeftContacts = sum(graph.LeftContact);
result.RightContacts = sum(graph.RightContact);
result.TotalTime = toc(totalTimer);
result.Pieces = pieces;
result.GeometryEdges = spatial.Edges;
result.Graph = graph;
end
