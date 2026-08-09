function result = buildFastGeometryEdges(pieces, cfg)
%BUILDFASTGEOMETRYEDGES Conservative SAP/axis filters followed by exact GJK.

pieceCount = numel(pieces.MediumID);
result.TotalPossiblePairs = pieceCount * (pieceCount - 1) / 2;

timerValue = tic;
aabb = computeExpandedAABB(pieces, cfg.AABBMargin);
candidatePairs = sweepAndPruneCandidates(aabb, pieces.MediumID);
result.TimeSAP = toc(timerValue);
result.AABBCandidates = size(candidatePairs, 1);

timerValue = tic;
axisKeep = false(result.AABBCandidates, 1);
axisDistances = zeros(result.AABBCandidates, 1);
for index = 1:result.AABBCandidates
    pair = candidatePairs(index, :);
    axisDistances(index) = segmentSegmentDistance( ...
        pieces.Start(pair(1), :), pieces.End(pair(1), :), ...
        pieces.Start(pair(2), :), pieces.End(pair(2), :));
    axisKeep(index) = axisDistances(index) <= cfg.BroadPhaseAxisThreshold;
end
axisPairs = candidatePairs(axisKeep, :);
axisDistances = axisDistances(axisKeep);
result.TimeAxis = toc(timerValue);
result.AxisCandidates = size(axisPairs, 1);
result.GJKCalls = result.AxisCandidates;

timerValue = tic;
edgeKeep = false(result.AxisCandidates, 1);
exactDistances = zeros(result.AxisCandidates, 1);
for index = 1:result.AxisCandidates
    pair = axisPairs(index, :);
    [exactDistances(index), ~, ~, ~, converged] = gjkCylinderDistance( ...
        pieces.Start(pair(1), :), pieces.End(pair(1), :), cfg.CylinderRadius, ...
        pieces.Start(pair(2), :), pieces.End(pair(2), :), cfg.CylinderRadius, ...
        cfg.GJKTolerance, cfg.GJKMaxIterations);
    if ~converged
        error('buildFastGeometryEdges:GJKNotConverged', ...
            'GJK failed for Piece pair %d-%d.', pair(1), pair(2));
    end
    edgeKeep(index) = exactDistances(index) <= ...
        cfg.ConductionGap + cfg.ContactTolerance;
end
result.TimeGJK = toc(timerValue);
result.Edges = axisPairs(edgeKeep, :);
result.AxisDistance = axisDistances(edgeKeep);
result.ExactDistance = exactDistances(edgeKeep);
result.TrueGeometryEdges = size(result.Edges, 1);
end
