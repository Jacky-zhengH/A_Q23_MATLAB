function [passed, lines] = testGJKCylinderDistanceQ23(cfg)
%TESTGJKCYLINDERDISTANCEQ23 Core Q1 GJK regressions after isolated copy.

radius = cfg.CylinderRadius;
cases = cell(4, 1);
cases{1} = {[-100 0 0], [100 0 0], [-100 61 0], [100 61 0], 1, 'side-side'};
cases{2} = {[-100 0 0], [100 0 0], [150 0 0], [350 0 0], 50, 'flat-end'};
cases{3} = {[-100 0 0], [100 0 0], [-100 50 0], [100 50 0], 0, 'intersection'};
cases{4} = {[-100 0 0], [100 0 0], [0 -100 0], [0 100 0], 0, 'crossing'};
passed = true;
lines = cell(0, 1);
for index = 1:numel(cases)
    item = cases{index};
    [distance, ~, ~, iterations, converged] = gjkCylinderDistance( ...
        item{1}, item{2}, radius, item{3}, item{4}, radius, ...
        cfg.GJKTolerance, cfg.GJKMaxIterations);
    ok = converged && abs(distance - item{5}) <= 1e-6;
    passed = passed && ok;
    lines{end + 1, 1} = sprintf('GJK %s d=%.12g expected=%.12g iter=%d PASS=%d', ...
        item{6}, distance, item{5}, iterations, ok); %#ok<AGROW>
end
item = cases{1};
distanceAB = gjkCylinderDistance(item{1}, item{2}, radius, item{3}, item{4}, ...
    radius, cfg.GJKTolerance, cfg.GJKMaxIterations);
distanceBA = gjkCylinderDistance(item{3}, item{4}, radius, item{1}, item{2}, ...
    radius, cfg.GJKTolerance, cfg.GJKMaxIterations);
ok = abs(distanceAB - distanceBA) <= 1e-8;
passed = passed && ok;
lines{end + 1, 1} = sprintf('GJK symmetry dAB=%.12g dBA=%.12g PASS=%d', ...
    distanceAB, distanceBA, ok);

% Fixed near-contact pair discovered by the V1 Pilot gate. At 1e-9 nm the
% Q1 reducer can numerically stagnate; the configured 1e-8 nm must converge.
rng(cfg.BaseSeed + 10, 'twister');
media = generateRandomMedia(cfg.Nmax, cfg);
pieces = wrapMediaToPieces(media, cfg);
first = 126;
second = 573;
axisDistance = segmentSegmentDistance(pieces.Start(first, :), ...
    pieces.End(first, :), pieces.Start(second, :), pieces.End(second, :));
[distance, ~, ~, iterations, converged] = gjkCylinderDistance( ...
    pieces.Start(first, :), pieces.End(first, :), radius, ...
    pieces.Start(second, :), pieces.End(second, :), radius, ...
    cfg.GJKTolerance, cfg.GJKMaxIterations);
expected = axisDistance - 2 * radius;
ok = converged && abs(distance - expected) <= 1e-8 && distance <= cfg.ConductionGap;
passed = passed && ok;
lines{end + 1, 1} = sprintf( ...
    'GJK fixed near-contact d=%.12g expected=%.12g iter=%d converged=%d PASS=%d', ...
    distance, expected, iterations, converged, ok);
end
