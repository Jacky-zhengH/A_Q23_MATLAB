function candidatePairs = sweepAndPruneCandidates(aabb, mediumIDs)
%SWEEPANDPRUNECANDIDATES Static X sweep with Y/Z overlap checks.

pieceCount = size(aabb, 1);
[~, order] = sort(aabb(:, 1));
active = zeros(pieceCount, 1);
activeCount = 0;
capacity = max(1024, 4 * pieceCount);
candidatePairs = zeros(capacity, 2);
candidateCount = 0;

for orderIndex = 1:pieceCount
    current = order(orderIndex);
    currentXMin = aabb(current, 1);
    if activeCount > 0
        keep = aabb(active(1:activeCount), 2) >= currentXMin;
        kept = active(1:activeCount);
        kept = kept(keep);
        activeCount = numel(kept);
        active(1:activeCount) = kept;
    end

    for activeIndex = 1:activeCount
        other = active(activeIndex);
        if mediumIDs(other) == mediumIDs(current)
            continue;
        end
        overlapY = aabb(other, 4) >= aabb(current, 3) && ...
            aabb(current, 4) >= aabb(other, 3);
        overlapZ = aabb(other, 6) >= aabb(current, 5) && ...
            aabb(current, 6) >= aabb(other, 5);
        if overlapY && overlapZ
            candidateCount = candidateCount + 1;
            if candidateCount > size(candidatePairs, 1)
                candidatePairs = [candidatePairs; zeros(capacity, 2)]; %#ok<AGROW>
            end
            candidatePairs(candidateCount, :) = sort([other current]);
        end
    end

    activeCount = activeCount + 1;
    active(activeCount) = current;
end

candidatePairs = candidatePairs(1:candidateCount, :);
end
