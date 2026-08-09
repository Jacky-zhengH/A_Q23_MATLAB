function saveGJKFailureDiagnostic(trialIndex, seed, cfg, paths, exception)
%SAVEGJKFAILUREDIAGNOSTIC Recreate failed pair and try only more iterations.

diagnostic.Trial = trialIndex;
diagnostic.Seed = seed;
diagnostic.ExceptionIdentifier = exception.identifier;
diagnostic.ExceptionMessage = exception.message;
diagnostic.Pair = [NaN NaN];
diagnostic.DiagnosticMaxIterations = cfg.DiagnosticGJKMaxIterations;
diagnostic.DiagnosticConverged = false;
diagnostic.DiagnosticDistance = NaN;

tokens = regexp(exception.message, 'Piece pair ([0-9]+)-([0-9]+)', 'tokens');
if ~isempty(tokens)
    pair = [str2double(tokens{1}{1}), str2double(tokens{1}{2})];
    rng(seed, 'twister');
    media = generateRandomMedia(cfg.Nmax, cfg);
    pieces = wrapMediaToPieces(media, cfg);
    diagnostic.Pair = pair;
    diagnostic.MediumID = pieces.MediumID(pair);
    diagnostic.Start = pieces.Start(pair, :);
    diagnostic.End = pieces.End(pair, :);
    diagnostic.AxisDistance = segmentSegmentDistance( ...
        pieces.Start(pair(1), :), pieces.End(pair(1), :), ...
        pieces.Start(pair(2), :), pieces.End(pair(2), :));
    [diagnostic.DiagnosticDistance, ~, ~, diagnostic.DiagnosticIterations, ...
        diagnostic.DiagnosticConverged] = gjkCylinderDistance( ...
        pieces.Start(pair(1), :), pieces.End(pair(1), :), cfg.CylinderRadius, ...
        pieces.Start(pair(2), :), pieces.End(pair(2), :), cfg.CylinderRadius, ...
        cfg.GJKTolerance, cfg.DiagnosticGJKMaxIterations);
end
path = fullfile(paths.Logs, sprintf('gjk_failure_trial%04d.mat', trialIndex));
save(path, 'diagnostic', '-v7');
end
