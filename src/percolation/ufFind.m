function [uf, root] = ufFind(uf, node)
%UFFIND Find with full path compression.

root = node;
while uf.Parent(root) ~= root
    root = uf.Parent(root);
end
while uf.Parent(node) ~= node
    next = uf.Parent(node);
    uf.Parent(node) = root;
    node = next;
end
end
