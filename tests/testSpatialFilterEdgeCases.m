function [passed, lines, details] = testSpatialFilterEdgeCases(cfg)
%TESTSPATIALFILTEREDGECASES Hand-built conservative-filter boundary cases.

margin = cfg.AABBMargin;
caseData = cell(8, 1);
caseData{1} = {'X_AABB_TOUCH', [0 -100 0], [0 100 0], ...
    [2*margin -100 0], [2*margin 100 0], false};
caseData{2} = {'Y_AABB_TOUCH', [-100 0 0], [100 0 0], ...
    [-100 2*margin 0], [100 2*margin 0], false};
caseData{3} = {'Z_AABB_TOUCH', [-100 0 0], [100 0 0], ...
    [-100 0 2*margin], [100 0 2*margin], false};
caseData{4} = {'AXIS_61P8', [-100 0 0], [100 0 0], ...
    [-100 cfg.BroadPhaseAxisThreshold 0], ...
    [100 cfg.BroadPhaseAxisThreshold 0], true};
caseData{5} = {'CYLINDER_GAP_1P8', [-150 0 0], [150 0 0], ...
    [-150 2*cfg.CylinderRadius+cfg.ConductionGap 0], ...
    [150 2*cfg.CylinderRadius+cfg.ConductionGap 0], true};
caseData{6} = {'AABB_OVERLAP_NO_CONTACT', [-200 -200 0], [200 200 0], ...
    [-200 200 100], [200 -200 100], false};
caseData{7} = {'CAPSULE_FLAT_END_FALSE_POSITIVE', [-200 0 0], [0 0 0], ...
    [10 0 0], [210 0 0], false};
caseData{8} = {'SLANTED_AABB_OVERLAP', [-1000 -1000 -100], [1000 1000 -100], ...
    [-1000 1000 100], [1000 -1000 100], false};

details = repmat(struct('Case', '', 'FastEdges', 0, 'BruteEdges', 0, ...
    'ExpectedEdge', false, 'Passed', false), 8, 1);
passed = true;
lines = cell(0, 1);
for index = 1:numel(caseData)
    item = caseData{index};
    pieces = makePieces(item{2}, item{3}, item{4}, item{5});
    fast = buildFastGeometryEdges(pieces, cfg);
    brute = bruteForceGeometryEdges(pieces, cfg);
    same = isequal(sortrows(fast.Edges), sortrows(brute.Edges));
    actualEdge = size(brute.Edges, 1) == 1;
    ok = same && actualEdge == item{6};
    passed = passed && ok;
    details(index).Case = item{1};
    details(index).FastEdges = size(fast.Edges, 1);
    details(index).BruteEdges = size(brute.Edges, 1);
    details(index).ExpectedEdge = item{6};
    details(index).Passed = ok;
    lines{end + 1, 1} = sprintf( ...
        'SAP EDGE CASE %d %s fast=%d brute=%d expected=%d PASS=%d', ...
        index, item{1}, size(fast.Edges, 1), size(brute.Edges, 1), ...
        item{6}, ok); %#ok<AGROW>
end
end

function pieces = makePieces(startA, endA, startB, endB)
pieces.MediumID = [1; 2];
pieces.PieceIndex = [1; 1];
pieces.Start = [startA; startB];
pieces.End = [endA; endB];
pieces.Translation = zeros(2, 3);
pieces.PieceLength = [norm(endA-startA); norm(endB-startB)];
pieces.BoundarySequence = {'NONE'; 'NONE'};
end
