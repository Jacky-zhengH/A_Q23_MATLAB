function aabb = computeExpandedAABB(pieces, margin)
%COMPUTEEXPANDEDAABB Axis AABBs expanded conservatively on all sides.

minimumPoint = min(pieces.Start, pieces.End) - margin;
maximumPoint = max(pieces.Start, pieces.End) + margin;
aabb = [minimumPoint(:, 1), maximumPoint(:, 1), ...
        minimumPoint(:, 2), maximumPoint(:, 2), ...
        minimumPoint(:, 3), maximumPoint(:, 3)];
end
