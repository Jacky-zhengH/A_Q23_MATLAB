function graph = buildActivatedEdges(pieces, geometryEdges, cfg)
%BUILDACTIVATEDEDGES Add electrode contacts and edge activation counts.

pieceCount = numel(pieces.MediumID);
leftNode = pieceCount + 1;
rightNode = pieceCount + 2;
geometryCount = size(geometryEdges, 1);
activation = zeros(geometryCount, 1);
for index = 1:geometryCount
    activation(index) = max(pieces.MediumID(geometryEdges(index, :)));
end

leftContact = false(pieceCount, 1);
rightContact = false(pieceCount, 1);
leftDistance = zeros(pieceCount, 1);
rightDistance = zeros(pieceCount, 1);
for index = 1:pieceCount
    [leftDistance(index), rightDistance(index)] = cylinderPlaneDistance( ...
        pieces.Start(index, :), pieces.End(index, :), ...
        cfg.CylinderRadius, cfg.BoxHalf);
    leftContact(index) = leftDistance(index) <= ...
        cfg.ConductionGap + cfg.ContactTolerance;
    rightContact(index) = rightDistance(index) <= ...
        cfg.ConductionGap + cfg.ContactTolerance;
end

leftPieces = find(leftContact);
rightPieces = find(rightContact);
leftEdges = [leftPieces, repmat(leftNode, numel(leftPieces), 1)];
rightEdges = [rightPieces, repmat(rightNode, numel(rightPieces), 1)];
graph.Edges = [geometryEdges; leftEdges; rightEdges];
graph.ActivationCount = [activation; pieces.MediumID(leftPieces); ...
    pieces.MediumID(rightPieces)];
graph.LeftNode = leftNode;
graph.RightNode = rightNode;
graph.NodeCount = pieceCount + 2;
graph.LeftContact = leftContact;
graph.RightContact = rightContact;
graph.LeftDistance = leftDistance;
graph.RightDistance = rightDistance;
end
