function pieces = wrapMediaToPieces(media, cfg)
%WRAPMEDIATOPIECES Apply boundary wrapping to all complete media.

mediumCount = numel(media.MediumID);
maximumPieces = 4 * mediumCount;
mediumID = zeros(maximumPieces, 1);
pieceIndex = zeros(maximumPieces, 1);
startPoint = zeros(maximumPieces, 3);
endPoint = zeros(maximumPieces, 3);
translation = zeros(maximumPieces, 3);
pieceLength = zeros(maximumPieces, 1);
boundarySequence = cell(maximumPieces, 1);

cursor = 0;
for mediumIndex = 1:mediumCount
    wrapped = wrapSegmentToBox(media.Start(mediumIndex, :), ...
        media.End(mediumIndex, :), cfg.BoxHalf, cfg.BoxSide, cfg.WrapTolerance);
    count = size(wrapped.Start, 1);
    if count > 4
        error('wrapMediaToPieces:UnexpectedPieceCount', ...
            'A 5000 nm medium produced more than four Pieces.');
    end
    [sequence, ~] = extractBoundaryEvents(wrapped.Translation, cfg.WrapTolerance);
    target = cursor + (1:count);
    mediumID(target) = media.MediumID(mediumIndex);
    pieceIndex(target) = (1:count)';
    startPoint(target, :) = wrapped.Start;
    endPoint(target, :) = wrapped.End;
    translation(target, :) = wrapped.Translation;
    pieceLength(target) = wrapped.Length;
    boundarySequence(target) = repmat({sequence}, count, 1);
    cursor = cursor + count;
end

pieces.MediumID = mediumID(1:cursor);
pieces.PieceIndex = pieceIndex(1:cursor);
pieces.Start = startPoint(1:cursor, :);
pieces.End = endPoint(1:cursor, :);
pieces.Translation = translation(1:cursor, :);
pieces.PieceLength = pieceLength(1:cursor);
pieces.BoundarySequence = boundarySequence(1:cursor);
end
