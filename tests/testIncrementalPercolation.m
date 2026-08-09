function [passed, lines] = testIncrementalPercolation()
%TESTINCREMENTALPERCOLATION Synthetic activation and union-find gate.

% Nodes 1..4 are Pieces, 5=LEFT, 6=RIGHT. The first full path appears at 4.
edges = [5 1; 1 2; 2 3; 3 4; 4 6];
activation = [1; 2; 3; 4; 4];
Nc = findFirstPercolationCount(6, 5, 6, edges, activation, 6);

% A graph with two electrode contacts but no physical Piece-Piece edge must fail.
separateEdges = [3 1; 2 4];
separateActivation = [1; 1];
separateNc = findFirstPercolationCount(4, 3, 4, ...
    separateEdges, separateActivation, 3);
passed = Nc == 4 && isinf(separateNc);
lines = {sprintf('Incremental DSU Nc=%g expected=4 PASS=%d', Nc, Nc == 4), ...
    sprintf('No hidden same-medium connection Nc=Inf PASS=%d', isinf(separateNc))};
end
