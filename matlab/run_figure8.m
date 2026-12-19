% RUN_FIGURE8  Validate the code on a known periodic solution.
%   Three equal masses chase each other around a figure-eight (Chenciner &
%   Montgomery, 2000). If the code is right, each body returns to its
%   starting point after exactly one period T = 6.32591398.

S = plotStyle();
s = initialConditions('figure8');
perPeriod = 2000;  nper = 3;
dt     = s.T / perPeriod;
nsteps = nper * perPeriod;

out = integrate(s.pos, s.vel, s.mass, dt, nsteps, 'rk4', s.G, s.soft);

p0 = squeeze(out.pos(1, :, :));
p1 = squeeze(out.pos(perPeriod + 1, :, :));
closure = norm(p1 - p0, 'fro');
fprintf('Closure error after one period: %.3e\n', closure);
fprintf('Max relative energy error:      %.3e\n', ...
        max(abs((out.E - out.E(1)) / out.E(1))));

fig = newFigure('Figure-eight validation', ...
    'Validation: the figure-eight three-body orbit', { ...
    ['What it is for: a test against a published, exactly periodic solution. ' ...
     'Agreement here means the force law, the integrator and the initial conditions ' ...
     'are all implemented correctly.'], ...
    ['What to look for: one smooth figure-eight traced by all three bodies (left). ' ...
     'Right: how far body 1 is from its starting point. It should dip to nearly zero at ' ...
     'each multiple of the period (dashed lines); the closer to zero, the better the code.']});

ax1 = gridAxes(fig, 1, 1, 1, 2);
for i = 1:3
    plot(ax1, out.pos(:, i, 1), out.pos(:, i, 2), 'LineWidth', 1.6, ...
         'Color', S.colors(i, :));
    plot(ax1, p0(i, 1), p0(i, 2), 'o', 'MarkerSize', 9, ...
         'MarkerFaceColor', S.colors(i, :), 'MarkerEdgeColor', 'k');
end
axis(ax1, 'equal');
xlabel(ax1, 'x'); ylabel(ax1, 'y');
title(ax1, 'Orbits (circles mark the start)');
text(ax1, 0.02, 0.04, sprintf('closure error after 1 period: %.1e', closure), ...
     'Units', 'normalized', 'FontName', S.font, 'Color', S.text);

ax2 = gridAxes(fig, 1, 2, 1, 2);
d = sqrt(sum((squeeze(out.pos(:, 1, :)) - squeeze(out.pos(1, 1, :))') .^ 2, 2));
plot(ax2, out.t, d, 'LineWidth', 1.8, 'Color', S.colors(1, :));
for q = 1:nper
    plot(ax2, q * s.T * [1 1], [0 max(d)], '--', 'Color', S.grid, ...
         'HandleVisibility', 'off');
end
xlabel(ax2, 'time'); ylabel(ax2, 'distance of body 1 from its start');
title(ax2, 'Does the orbit close?');

animate_orbit(out, struct( ...
    'Title', 'Figure-eight three-body orbit', ...
    'Names', {{'Body 1', 'Body 2', 'Body 3'}}, 'Mass', s.mass, ...
    'Caption', {{ ...
        'What it is for: a visual check of the figure-eight solution. The three bodies share one path and stay evenly spaced along it.', ...
        'How to use it: press Play. Use the Speed slider to slow down or speed up, Trail to change how much path stays visible, and the Time slider to scrub to any moment.'}}));
