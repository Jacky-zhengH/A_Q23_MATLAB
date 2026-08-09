function result = bruteForceGeometryEdges(pieces, cfg)
%BRUTEFORCEGEOMETRYEDGES Small-test reference without AABB or SAP.

pieceCount = numel(pieces.MediumID);
result.TotalPossiblePairs = pieceCount * (pieceCount - 1) / 2;
capacity = max(128, pieceCount);
axisPairs = zeros(capacity, 2);
axisDistances = zeros(capacity, 1);
axisCount = 0;

for first = 1:(pieceCount - 1)
    for second = (first + 1):pieceCount
        if pieces.MediumID(first) == pieces.MediumID(second)
            continue;
        end
        distance = segmentSegmentDistance(pieces.Start(first, :), ...
            pieces.End(first, :), pieces.Start(second, :), pieces.End(second, :));
        if distance <= cfg.BroadPhaseAxisThreshold
            axisCount = axisCount + 1;
            if axisCount > size(axisPairs, 1)
                axisPairs = [axisPairs; zeros(capacity, 2)]; %#ok<AGROW>
                axisDistances = [axisDistances; zeros(capacity, 1)]; %#ok<AGROW>
            end
            axisPairs(axisCount, :) = [first second];
            axisDistances(axisCount) = distance;
        end
    end
end
axisPairs = axisPairs(1:axisCount, :);
axisDistances = axisDistances(1:axisCount);

edgeKeep = false(axisCount, 1);
exactDistances = zeros(axisCount, 1);
for index = 1:axisCount
    pair = axisPairs(index, :);
    [exactDistances(index), ~, ~, ~, converged] = gjkCylinderDistance( ...
        pieces.Start(pair(1), :), pieces.End(pair(1), :), cfg.CylinderRadius, ...
        pieces.Start(pair(2), :), pieces.End(pair(2), :), cfg.CylinderRadius, ...
        cfg.GJKTolerance, cfg.GJKMaxIterations);
    if ~converged
        error('bruteForceGeometryEdges:GJKNotConverged', ...
            'GJK failed for Piece pair %d-%d.', pair(1), pair(2));
    end
    edgeKeep(index) = exactDistances(index) <= ...
        cfg.ConductionGap + cfg.ContactTolerance;
end

result.AxisCandidates = axisCount;
result.GJKCalls = axisCount;
result.Edges = axisPairs(edgeKeep, :);
result.AxisDistance = axisDistances(edgeKeep);
result.ExactDistance = exactDistances(edgeKeep);
result.TrueGeometryEdges = size(result.Edges, 1);
end
