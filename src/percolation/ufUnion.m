function uf = ufUnion(uf, first, second)
%UFUNION Union by component size.

[uf, firstRoot] = ufFind(uf, first);
[uf, secondRoot] = ufFind(uf, second);
if firstRoot == secondRoot
    return;
end
if uf.Size(firstRoot) < uf.Size(secondRoot)
    temporary = firstRoot;
    firstRoot = secondRoot;
    secondRoot = temporary;
end
uf.Parent(secondRoot) = firstRoot;
uf.Size(firstRoot) = uf.Size(firstRoot) + uf.Size(secondRoot);
end
