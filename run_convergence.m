% RUN_CONVERGENCE  Does each integrator converge at its theoretical rate?
%   Integrates one Kepler period with a range of timesteps and compares the
%   final positions against a high-resolution RK4 reference.

S = plotStyle();
s = initialConditions('kepler');

schemes = {'euler', 'leapfrog', 'rk4'};
labels  = {'Euler', 'Leapfrog', 'RK4'};
order   = [1 2 4];                          % theoretical orders
nlist   = [200 400 800 1600 3200];          % steps per period
nref    = 25600;                            % reference resolution (RK4)
dts     = s.T ./ nlist;

ref  = integrate(s.pos, s.vel, s.mass, s.T / nref, nref, 'rk4', s.G, s.soft);
xref = squeeze(ref.pos(end, :, :));

err   = zeros(numel(schemes), numel(nlist));
drift = zeros(numel(schemes), numel(nlist));
for m = 1:numel(schemes)
    for j = 1:numel(nlist)
        out = integrate(s.pos, s.vel, s.mass, dts(j), nlist(j), ...
                        schemes{m}, s.G, s.soft);
        err(m, j)   = norm(squeeze(out.pos(end, :, :)) - xref, 'fro');
        drift(m, j) = max(abs((out.E - out.E(1)) / out.E(1)));
    end
end

% Measured order from the finest three points
slope = zeros(1, numel(schemes));
fprintf('\nMeasured convergence order (expected 1, 2, 4):\n');
for m = 1:numel(schemes)
    p = polyfit(log(dts(end-2:end)), log(err(m, end-2:end)), 1);
    slope(m) = p(1);
    fprintf('  %-9s %.2f\n', labels{m}, slope(m));
end

fig = newFigure('Convergence', 'Convergence study on a Kepler orbit', { ...
    ['What it is for: this is how you verify the code is correct. Halving the ' ...
     'timestep should shrink the error by a predictable factor (2^order). Measuring ' ...
     'the slope on a log-log plot checks each integrator against theory.'], ...
    ['What to look for: slopes near 1 (Euler), 2 (leapfrog) and 4 (RK4); the dashed ' ...
     'lines show the ideal slopes. Right: how the worst-case energy error shrinks as ' ...
     'the timestep gets smaller.']});

ax1 = gridAxes(fig, 1, 1, 1, 2);
for m = 1:numel(schemes)
    c = S.colors(m, :);
    ideal = err(m, 1) * (dts / dts(1)) .^ order(m);
    plot(ax1, dts, ideal, '--', 'Color', 0.5 * c + 0.5, 'LineWidth', 1.2, ...
         'HandleVisibility', 'off');
    plot(ax1, dts, err(m, :), '-o', 'Color', c, 'LineWidth', 1.8, ...
         'MarkerFaceColor', c, 'MarkerSize', 6, ...
         'DisplayName', sprintf('%s (slope %.2f)', labels{m}, slope(m)));
end
set(ax1, 'XScale', 'log', 'YScale', 'log');
xlabel(ax1, 'timestep dt'); ylabel(ax1, 'position error after one period');
title(ax1, 'Error vs. timestep');
legend(ax1, 'Location', 'southeast', 'Box', 'off');

ax2 = gridAxes(fig, 1, 2, 1, 2);
for m = 1:numel(schemes)
    c = S.colors(m, :);
    plot(ax2, dts, drift(m, :), '-o', 'Color', c, 'LineWidth', 1.8, ...
         'MarkerFaceColor', c, 'MarkerSize', 6);
end
set(ax2, 'XScale', 'log', 'YScale', 'log');
xlabel(ax2, 'timestep dt'); ylabel(ax2, 'max |relative energy error|');
title(ax2, 'Energy error vs. timestep');
legend(ax2, labels, 'Location', 'southeast', 'Box', 'off');
