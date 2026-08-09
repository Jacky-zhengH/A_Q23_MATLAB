function uf = ufCreate(nodeCount)
%UFCREATE Create a disjoint-set forest.

uf.Parent = (1:nodeCount)';
uf.Size = ones(nodeCount, 1);
end
