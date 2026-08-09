function media = generateRandomMedia(mediumCount, cfg)
%GENERATERANDOMMEDIA Generate complete cylinders before boundary wrapping.

media.MediumID = (1:mediumCount)';
media.Center = cfg.BoxSide * rand(mediumCount, 3) - cfg.BoxHalf;
media.Direction = sampleIsotropicDirections(mediumCount);
halfVector = (cfg.CylinderLength / 2) * media.Direction;
media.Start = media.Center - halfVector;
media.End = media.Center + halfVector;
end
