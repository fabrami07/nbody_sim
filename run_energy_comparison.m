% RUN_ENERGY_COMPARISON  Why the choice of integrator matters.
%   Evolves the same Kepler orbit with Euler, leapfrog and RK4 using the same
%   timestep, then compares how well each conserves total energy.

S = plotStyle();
s = initialConditions('kepler');
perOrbit = 500;  norbits = 50;
dt = s.T / perOrbit;
nsteps = perOrbit * norbits;

schemes = {'euler', 'leapfrog', 'rk4'};
labels  = {'Euler', 'Leapfrog', 'RK4'};
outs = cell(1, numel(schemes));
for m = 1:numel(schemes)
    outs{m} = integrate(s.pos, s.vel, s.mass, dt, nsteps, schemes{m}, s.G, s.soft);
end

fig = newFigure('Energy comparison', ...
    'Energy conservation: Euler vs. leapfrog vs. RK4', { ...
    ['What it is for: a correct gravity simulation must conserve total energy, ' ...
     'so energy drift is the quickest test of whether an integrator can be trusted. ' ...
     'All three methods use the same timestep here.'], ...
    ['What to look for: Euler''s error grows steadily and its orbit spirals outward (right). ' ...
     'RK4 starts far more accurate but still drifts. Leapfrog''s error oscillates inside ' ...
     'a fixed band and never grows, which is why it is the standard for long orbital runs.']});

ax1 = gridAxes(fig, 1, 1, 1, 2);
for m = 1:numel(schemes)
    relErr = abs((outs{m}.E - outs{m}.E(1)) / outs{m}.E(1));
    plot(ax1, outs{m}.t(2:end) / s.T, relErr(2:end) + 1e-17, ...
         'LineWidth', 1.8, 'Color', S.colors(m, :));
end
set(ax1, 'YScale', 'log');
xlabel(ax1, 'time (orbits)'); ylabel(ax1, '|relative energy error|');
title(ax1, 'Energy error over 50 orbits');
legend(ax1, labels, 'Location', 'southeast', 'Box', 'off');

ax2 = gridAxes(fig, 1, 2, 1, 2);
n5 = 5 * perOrbit + 1;                            % first five orbits only
styles = {'-', '-', '--'};
widths = [1.2 2.2 1.4];
for m = 1:numel(schemes)
    rel = squeeze(outs{m}.pos(1:n5, 2, :) - outs{m}.pos(1:n5, 1, :));
    plot(ax2, rel(:, 1), rel(:, 2), styles{m}, 'LineWidth', widths(m), ...
         'Color', S.colors(m, :));
end
plot(ax2, 0, 0, 'p', 'MarkerSize', 14, 'MarkerFaceColor', S.colors(5, :), ...
     'MarkerEdgeColor', 'k');
axis(ax2, 'equal');
xlabel(ax2, 'x'); ylabel(ax2, 'y');
title(ax2, 'Planet orbit relative to the star (first 5 orbits)');
