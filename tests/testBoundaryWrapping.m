function [passed, lines] = testBoundaryWrapping(cfg)
%TESTBOUNDARYWRAPPING One-to-four Piece and simultaneous boundary gates.

passed = true;
lines = cell(0, 1);
cases = cell(4, 1);
cases{1} = {[-2500 0 0], [2500 0 0], 1, 'NONE'};
cases{2} = {[1000 0 0], [6000 0 0], 2, 'X'};
cases{3} = {[-3000 0 -3000], [-7000 0 -6000], 3, 'X>Z'};
dz = sqrt(5000^2 - 3000^2 - 3000^2);
cases{4} = {[4500 4000 3500], [7500 7000 3500 + dz], 4, 'X>Y>Z'};

for index = 1:numel(cases)
    item = cases{index};
    wrapped = wrapSegmentToBox(item{1}, item{2}, cfg.BoxHalf, ...
        cfg.BoxSide, cfg.WrapTolerance);
    [sequence, ~] = extractBoundaryEvents(wrapped.Translation, cfg.WrapTolerance);
    inside = all(wrapped.Start(:) >= -cfg.BoxHalf - 1e-6) && ...
        all(wrapped.Start(:) <= cfg.BoxHalf + 1e-6) && ...
        all(wrapped.End(:) >= -cfg.BoxHalf - 1e-6) && ...
        all(wrapped.End(:) <= cfg.BoxHalf + 1e-6);
    ok = size(wrapped.Start, 1) == item{3} && strcmp(sequence, item{4}) && ...
        abs(sum(wrapped.Length) - cfg.CylinderLength) <= 1e-6 && inside;
    passed = passed && ok;
    lines{end + 1, 1} = sprintf('%d-Piece sequence=%s inside=%d length=%.12g PASS=%d', ...
        item{3}, sequence, inside, sum(wrapped.Length), ok); %#ok<AGROW>
end

step = 5000 / sqrt(2);
wrapped = wrapSegmentToBox([4000 4000 0], [4000+step 4000+step 0], ...
    cfg.BoxHalf, cfg.BoxSide, cfg.WrapTolerance);
[sequence, ~] = extractBoundaryEvents(wrapped.Translation, cfg.WrapTolerance);
ok = size(wrapped.Start, 1) == 2 && strcmp(sequence, 'XY_SIMULTANEOUS') && ...
    all(wrapped.Length > cfg.WrapTolerance) && ...
    abs(sum(wrapped.Length) - cfg.CylinderLength) <= 1e-6;
passed = passed && ok;
lines{end + 1, 1} = sprintf('Simultaneous XY sequence=%s PASS=%d', sequence, ok);

step = 5000 / sqrt(3);
wrapped = wrapSegmentToBox([4000 4000 4000], ...
    [4000+step 4000+step 4000+step], cfg.BoxHalf, cfg.BoxSide, cfg.WrapTolerance);
[sequence, ~] = extractBoundaryEvents(wrapped.Translation, cfg.WrapTolerance);
ok = size(wrapped.Start, 1) == 2 && strcmp(sequence, 'XYZ_SIMULTANEOUS') && ...
    all(wrapped.Length > cfg.WrapTolerance) && ...
    abs(sum(wrapped.Length) - cfg.CylinderLength) <= 1e-6;
passed = passed && ok;
lines{end + 1, 1} = sprintf('Simultaneous XYZ sequence=%s PASS=%d', sequence, ok);
end
