function Nc = findFirstPercolationCount(nodeCount, leftNode, rightNode, ...
        edges, activationCount, Nmax)
%FINDFIRSTPERCOLATIONCOUNT First medium count connecting LEFT and RIGHT.

if size(edges, 1) ~= numel(activationCount)
    error('findFirstPercolationCount:SizeMismatch', ...
        'Each edge must have exactly one activation count.');
end
if isempty(edges)
    Nc = Inf;
    return;
end

[sortedActivation, order] = sort(activationCount(:));
sortedEdges = edges(order, :);
uf = ufCreate(nodeCount);
cursor = 1;
edgeCount = size(sortedEdges, 1);

for mediumCount = 1:Nmax
    while cursor <= edgeCount && sortedActivation(cursor) == mediumCount
        uf = ufUnion(uf, sortedEdges(cursor, 1), sortedEdges(cursor, 2));
        cursor = cursor + 1;
    end
    [uf, leftRoot] = ufFind(uf, leftNode);
    [uf, rightRoot] = ufFind(uf, rightNode);
    if leftRoot == rightRoot
        Nc = mediumCount;
        return;
    end
end
Nc = Inf;
end
