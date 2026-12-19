% RUN_CHAOS  Sensitive dependence on initial conditions.
%   Run the Pythagorean three-body problem twice, with one coordinate differing
%   by 1e-9, and track how the separation between the two runs grows.
%   Exponential growth appears as a straight line on a semilog plot, and its
%   slope is the (largest) Lyapunov exponent.
%
%   Notes:
%   - The system is softened (soft = 0.05). Without softening, close encounters
%     break a fixed timestep (an adaptive timestep is a natural next step), and
%     the exponent depends somewhat on the softening.
%   - This runs 2 x 120,000 RK4 steps, so expect it to take a minute or more.
%   - Only trust the result if the printed energy error stays small.

S = plotStyle();
s  = initialConditions('pythagorean');
dt = 5e-4;
nsteps = round(s.T / dt);
delta  = 1e-9;

a = integrate(s.pos, s.vel, s.mass, dt, nsteps, 'rk4', s.G, s.soft);
pos2 = s.pos;  pos2(1, 1) = pos2(1, 1) + delta;
b = integrate(pos2, s.vel, s.mass, dt, nsteps, 'rk4', s.G, s.soft);

sep = sqrt(sum(sum((a.pos - b.pos) .^ 2, 3), 2));   % distance between the runs

win = sep > 1e-8 & sep < 1e-3;                      % exponential-growth window
if nnz(win) < 10
    warning('Growth window is too small to fit; try a longer run.');
    p = [NaN NaN];
else
    p = polyfit(a.t(win), log(sep(win)), 1);
end
fprintf('Estimated Lyapunov exponent: %.2f per time unit\n', p(1));
fprintf('Max relative energy error:   %.3e\n', max(abs((a.E - a.E(1)) / a.E(1))));

fig = newFigure('Chaos', 'Chaos: tiny differences grow exponentially', { ...
    ['What it is for: to show why long-term prediction fails for three or more bodies. ' ...
     'Two runs start 1e-9 apart. Left: the gap between them over time. Right: the two ' ...
     'trajectories, solid and dashed, which look identical at first.'], ...
    ['What to look for: a straight-line rise on the log plot (exponential growth), whose ' ...
     'slope is the Lyapunov exponent, until the gap saturates at the size of the system. ' ...
     'The shaded band is the window used for the fit.']});

ax1 = gridAxes(fig, 1, 1, 1, 2);
if any(win)
    t1 = a.t(find(win, 1, 'first'));  t2 = a.t(find(win, 1, 'last'));
    patch(ax1, [t1 t2 t2 t1], [1e-8 1e-8 1e-3 1e-3], S.colors(2, :), ...
          'FaceAlpha', 0.10, 'EdgeColor', 'none', 'HandleVisibility', 'off');
end
plot(ax1, a.t, sep, 'LineWidth', 1.8, 'Color', S.colors(1, :), ...
     'DisplayName', 'separation between runs');
if ~isnan(p(1))
    plot(ax1, a.t(win), exp(polyval(p, a.t(win))), '--', 'LineWidth', 2, ...
         'Color', S.colors(2, :), ...
         'DisplayName', sprintf('fit: exponent = %.2f', p(1)));
end
set(ax1, 'YScale', 'log');
xlabel(ax1, 'time'); ylabel(ax1, 'separation between the two runs');
title(ax1, 'Divergence of nearby trajectories');
legend(ax1, 'Location', 'southeast', 'Box', 'off');

ax2 = gridAxes(fig, 1, 2, 1, 2);
for i = 1:3
    plot(ax2, a.pos(:, i, 1), a.pos(:, i, 2), '-', 'LineWidth', 1.4, ...
         'Color', S.colors(i, :));
    plot(ax2, b.pos(:, i, 1), b.pos(:, i, 2), '--', 'LineWidth', 1.0, ...
         'Color', 0.5 * S.colors(i, :));
end
axis(ax2, 'equal');
xlabel(ax2, 'x'); ylabel(ax2, 'y');
title(ax2, 'Both runs (solid vs. dashed)');

animate_orbit(a, struct( ...
    'Title', 'Chaos: two almost identical three-body runs', ...
    'Names', {{'m = 3', 'm = 4', 'm = 5'}}, 'Mass', s.mass, ...
    'Compare', b, 'CompareName', 'run with a 1e-9 change', ...
    'Caption', {{ ...
        'What it is for: the solid bodies and the dashed rings start 1e-9 apart. For a long time they sit on top of each other, then they suddenly part ways. That is chaos.', ...
        'How to use it: press Play and raise the Speed slider. Watch the rings drift off their bodies. Use the Time slider to find the moment they separate.'}}));
