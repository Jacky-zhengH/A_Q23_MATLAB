function directions = sampleIsotropicDirections(sampleCount)
%SAMPLEISOTROPICDIRECTIONS Draw unit vectors uniformly on the sphere.

z = 2 * rand(sampleCount, 1) - 1;
azimuth = 2 * pi * rand(sampleCount, 1);
radial = sqrt(max(0, 1 - z.^2));
directions = [radial .* cos(azimuth), radial .* sin(azimuth), z];
end
