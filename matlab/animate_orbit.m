function animate_orbit(out, opts)
%ANIMATE_ORBIT Interactive animation window with playback controls.
%   animate_orbit(out)        out = struct returned by integrate()
%   animate_orbit(out, opts)  opts is an optional struct with fields:
%       Title        headline text
%       Names        cell array of body names (for the legend)
%       Mass         N x 1 masses (heavier bodies are drawn bigger)
%       Caption      text under the controls: what the animation is for
%       Compare      a second integrate() result drawn as dashed "ghost"
%                    bodies (e.g. a slightly perturbed run)
%       CompareName  label for that second run
%
%   Controls: Play/Pause, Restart, Speed slider, Trail length menu, and a
%   Time slider to scrub to any moment. The window opens paused, and the
%   function returns immediately, so several animations can be open at once.

    if nargin < 2, opts = struct(); end
    S = plotStyle();  D = S.dark;

    pos = out.pos;  t = out.t(:);
    K = size(pos, 1);  N = size(pos, 2);
    names = getOpt(opts, 'Names', ...
        arrayfun(@(i) sprintf('Body %d', i), 1:N, 'UniformOutput', false));
    ttl   = getOpt(opts, 'Title', 'N-body animation');
    cap   = getOpt(opts, 'Caption', '');
    mass  = getOpt(opts, 'Mass', ones(N, 1));
    cmp   = getOpt(opts, 'Compare', []);
    cmpName = getOpt(opts, 'CompareName', 'comparison run');
    hasCmp = ~isempty(cmp);
    if hasCmp, pos2 = cmp.pos; end

    % Marker size grows with log(mass)
    lm = log10(mass(:));  span = max(lm) - min(lm);
    if span < 1e-9, ms = 11 * ones(N, 1); else, ms = 6 + 11 * (lm - min(lm)) / span; end

    % ---- figure and axes -------------------------------------------------
    fig = figure('Name', ttl, 'NumberTitle', 'off', 'Color', D.bg, ...
                 'Position', [120 60 960 780]);
    annotation(fig, 'textbox', [0.04 0.925 0.92 0.06], 'String', ttl, ...
        'EdgeColor', 'none', 'FontName', S.font, 'FontSize', 16, ...
        'FontWeight', 'bold', 'Color', D.text, 'VerticalAlignment', 'middle', ...
        'FitBoxToText', 'off', 'Interpreter', 'none');
    ax = axes('Parent', fig, 'Position', [0.08 0.34 0.88 0.58], ...
        'Color', D.axes, 'XColor', D.grid, 'YColor', D.grid, ...
        'FontName', S.font, 'FontSize', 10, 'Box', 'on', ...
        'GridColor', D.grid, 'GridAlpha', 0.20, 'Layer', 'top');
    hold(ax, 'on'); grid(ax, 'on'); axis(ax, 'equal');

    % Fixed square limits that contain every position of the run(s)
    allP = pos;
    if hasCmp, allP = cat(1, pos, pos2); end
    xs = allP(:, :, 1);  ys = allP(:, :, 2);
    xr = [min(xs(:)) max(xs(:))];  yr = [min(ys(:)) max(ys(:))];
    half = 0.5 * max(diff(xr), diff(yr)) * 1.12;
    if half == 0, half = 1; end
    xlim(ax, mean(xr) + [-half half]);  ylim(ax, mean(yr) + [-half half]);

    % ---- graphics objects ------------------------------------------------
    trail = gobjects(N, 1);  dots = gobjects(N, 1);
    gtrail = gobjects(N, 1); gdots = gobjects(N, 1);
    for b = 1:N
        c = D.colors(mod(b - 1, size(D.colors, 1)) + 1, :);
        if hasCmp
            gtrail(b) = plot(ax, NaN, NaN, '--', 'Color', 0.6 * c + 0.4 * D.text, ...
                             'LineWidth', 1.0);
            gdots(b)  = plot(ax, NaN, NaN, 'o', 'MarkerSize', ms(b) + 4, ...
                             'MarkerFaceColor', 'none', 'MarkerEdgeColor', c, ...
                             'LineWidth', 1.2);
        end
        trail(b) = plot(ax, NaN, NaN, '-', 'Color', c, 'LineWidth', 1.4);
        dots(b)  = plot(ax, NaN, NaN, 'o', 'MarkerSize', ms(b), ...
                        'MarkerFaceColor', c, 'MarkerEdgeColor', 'w', ...
                        'LineWidth', 0.8);
    end
    lg = legend(ax, dots, names, 'Location', 'northeast');
    set(lg, 'Color', D.axes, 'EdgeColor', D.grid);
    try, set(lg, 'TextColor', D.text); catch, end

    timeText = text(ax, 0.02, 0.97, '', 'Units', 'normalized', ...
        'Color', D.text, 'FontName', S.font, 'FontSize', 11, ...
        'VerticalAlignment', 'top', 'Interpreter', 'none');
    if hasCmp
        text(ax, 0.02, 0.03, sprintf('solid = main run     dashed ring = %s', cmpName), ...
            'Units', 'normalized', 'Color', D.text, 'FontName', S.font, ...
            'FontSize', 10, 'VerticalAlignment', 'bottom', 'Interpreter', 'none');
    end

    % ---- controls --------------------------------------------------------
    lblOpts = {'Style', 'text', 'Units', 'normalized', 'BackgroundColor', D.bg, ...
               'ForegroundColor', D.text, 'FontSize', 10, 'FontName', S.font};
    btnPlay  = uicontrol(fig, 'Style', 'pushbutton', 'String', 'Play', ...
        'Units', 'normalized', 'Position', [0.08 0.255 0.12 0.055], ...
        'FontSize', 11, 'FontWeight', 'bold', 'Callback', @onPlay);
    uicontrol(fig, 'Style', 'pushbutton', 'String', 'Restart', ...
        'Units', 'normalized', 'Position', [0.21 0.255 0.12 0.055], ...
        'FontSize', 11, 'Callback', @onRestart);
    lblSpeed = uicontrol(fig, lblOpts{:}, 'String', 'Speed 1x', ...
        'Position', [0.36 0.255 0.10 0.04], 'HorizontalAlignment', 'right');
    sldSpeed = uicontrol(fig, 'Style', 'slider', 'Min', -2, 'Max', 2, ...
        'Value', 0, 'SliderStep', [0.05 0.25], 'Units', 'normalized', ...
        'Position', [0.47 0.262 0.20 0.035], 'Callback', @onSpeed);
    uicontrol(fig, lblOpts{:}, 'String', 'Trail', ...
        'Position', [0.69 0.255 0.06 0.04], 'HorizontalAlignment', 'right');
    popTrail = uicontrol(fig, 'Style', 'popupmenu', ...
        'String', {'Short', 'Medium', 'Long', 'Full'}, 'Value', 2, ...
        'Units', 'normalized', 'Position', [0.76 0.255 0.15 0.05], ...
        'FontSize', 10, 'Callback', @onTrail);
    uicontrol(fig, lblOpts{:}, 'String', 'Time', ...
        'Position', [0.01 0.195 0.06 0.04], 'HorizontalAlignment', 'right');
    sldTime = uicontrol(fig, 'Style', 'slider', 'Min', 1, 'Max', max(K, 2), ...
        'Value', 1, 'SliderStep', [1 / max(1, K - 1), 0.05], ...
        'Units', 'normalized', 'Position', [0.08 0.20 0.83 0.035], ...
        'Callback', @onScrub);
    annotation(fig, 'textbox', [0.04 0.015 0.92 0.16], 'String', cap, ...
        'EdgeColor', 'none', 'BackgroundColor', D.captionBg, ...
        'FontName', S.font, 'FontSize', 10.5, 'Color', D.text, ...
        'VerticalAlignment', 'middle', 'Margin', 10, ...
        'FitBoxToText', 'off', 'Interpreter', 'none');
    set(fig, 'CloseRequestFcn', @onClose);

    % ---- playback state --------------------------------------------------
    k       = 1;                              % current frame (step index)
    playing = false;
    stride0 = max(1, round(K / 600));         % steps per frame at 1x (~600 frames)
    trailFrac = [0.03 0.10 0.30 1.0];
    nTrail  = max(2, round(trailFrac(2) * K));
    draw();

    % ---- nested functions (share the state above) ------------------------
    function draw()
        i0   = max(1, k - nTrail);
        step = max(1, round((k - i0 + 1) / 1500));   % thin very long trails
        idx  = i0:step:k;
        if idx(end) ~= k, idx(end + 1) = k; end
        for q = 1:N
            set(trail(q), 'XData', pos(idx, q, 1), 'YData', pos(idx, q, 2));
            set(dots(q),  'XData', pos(k, q, 1),   'YData', pos(k, q, 2));
            if hasCmp
                set(gtrail(q), 'XData', pos2(idx, q, 1), 'YData', pos2(idx, q, 2));
                set(gdots(q),  'XData', pos2(k, q, 1),   'YData', pos2(k, q, 2));
            end
        end
        set(timeText, 'String', sprintf('t = %.2f    (step %d of %d)', t(k), k, K));
        set(sldTime, 'Value', k);
    end

    function onPlay(~, ~)
        if playing                              % acts as Pause
            playing = false;
            set(btnPlay, 'String', 'Play');
            return
        end
        if k >= K, k = 1; end
        playing = true;
        set(btnPlay, 'String', 'Pause');
        while playing && ishghandle(fig)
            stride = max(1, round(stride0 * 2 ^ get(sldSpeed, 'Value')));
            k = min(K, k + stride);
            draw();
            if k >= K
                playing = false;
                set(btnPlay, 'String', 'Replay');
            end
            drawnow limitrate;
        end
    end

    function onRestart(~, ~)
        playing = false;
        k = 1;
        set(btnPlay, 'String', 'Play');
        draw();
    end

    function onScrub(~, ~)
        k = min(K, max(1, round(get(sldTime, 'Value'))));
        draw();
    end

    function onSpeed(~, ~)
        set(lblSpeed, 'String', sprintf('Speed %.2gx', 2 ^ get(sldSpeed, 'Value')));
    end

    function onTrail(~, ~)
        nTrail = max(2, round(trailFrac(get(popTrail, 'Value')) * K));
        draw();
    end

    function onClose(~, ~)
        playing = false;
        delete(fig);
    end
end

function v = getOpt(s, name, default)
    if isfield(s, name) && ~isempty(s.(name)), v = s.(name); else, v = default; end
end
