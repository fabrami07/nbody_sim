% RUN_THREEBODY  Sun + Earth-like planet + Jupiter-like planet (leapfrog).
%   Jupiter slightly perturbs the inner planet. This is the kind of problem
%   with no closed-form answer, which is the reason to simulate it.

S = plotStyle();
s = initialConditions('sunplanetjupiter');
dt     = 0.005;
nsteps = round(s.T / dt);

out = integrate(s.pos, s.vel, s.mass, dt, nsteps, 'leapfrog', s.G, s.soft);

fig = newFigure('Sun, planet, Jupiter', ...
    'Three-body system: Sun, an Earth-like planet and a Jupiter-like planet', { ...
    ['What it is for: a first real three-body problem. Left: the orbits. Top right: the ' ...
     'inner planet''s distance from the Sun, which would be a constant 1 if Jupiter were absent. ' ...
     'Bottom right: energy and angular momentum errors, which check that the run is trustworthy.'], ...
    ['What to look for: a small, slow wobble in the planet-Sun distance caused by Jupiter, ' ...
     'while both conservation errors stay tiny and bounded.']});

ax1 = gridAxes(fig, 1, 1, 2, 2, 2, 1);
names = {'Sun', 'Planet', 'Jupiter'};
for i = 1:3
    plot(ax1, out.pos(:, i, 1), out.pos(:, i, 2), 'LineWidth', 1.4, ...
         'Color', S.colors(i + (i == 1) * 4, :), 'DisplayName', names{i});
end
axis(ax1, 'equal');
xlabel(ax1, 'x'); ylabel(ax1, 'y');
title(ax1, 'Orbits');
legend(ax1, 'Location', 'northeast', 'Box', 'off');

ax2 = gridAxes(fig, 1, 2, 2, 2);
r = sqrt(sum((squeeze(out.pos(:, 2, :)) - squeeze(out.pos(:, 1, :))) .^ 2, 2));
plot(ax2, out.t / (2 * pi), r, 'LineWidth', 1.6, 'Color', S.colors(2, :));
xlabel(ax2, 'time (inner-planet orbits)'); ylabel(ax2, 'planet-Sun distance');
title(ax2, 'Jupiter''s perturbation of the inner planet');

ax3 = gridAxes(fig, 2, 2, 2, 2);
eErr = abs((out.E - out.E(1)) / out.E(1)) + 1e-17;
lErr = abs((out.L - out.L(1)) / out.L(1)) + 1e-17;
plot(ax3, out.t, eErr, 'LineWidth', 1.6, 'Color', S.colors(1, :), ...
     'DisplayName', 'energy');
plot(ax3, out.t, lErr, 'LineWidth', 1.6, 'Color', S.colors(3, :), ...
     'DisplayName', 'angular momentum');
set(ax3, 'YScale', 'log');
xlabel(ax3, 'time'); ylabel(ax3, '|relative error|');
title(ax3, 'Conservation checks');
legend(ax3, 'Location', 'southeast', 'Box', 'off');

animate_orbit(out, struct( ...
    'Title', 'Sun, planet and Jupiter', ...
    'Names', {names}, 'Mass', s.mass, ...
    'Caption', {{ ...
        'What it is for: watch the inner planet circle the Sun about every 6 time units while Jupiter moves slowly on the outside and tugs on it.', ...
        'How to use it: press Play, then raise the Speed slider because the full run covers about 100 inner orbits. Trail sets how much path stays visible; the Time slider scrubs to any moment.'}}));
