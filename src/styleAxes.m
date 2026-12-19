function styleAxes(ax)
%STYLEAXES Apply the shared look to an axes: clean ticks, light grid, bold title.
    S = plotStyle();
    set(ax, 'FontName', S.font, 'FontSize', S.fs, 'Color', S.bg, ...
        'XColor', S.text, 'YColor', S.text, 'Box', 'off', 'LineWidth', 0.8, ...
        'TickDir', 'out', 'GridColor', S.grid, 'GridAlpha', 0.20, ...
        'MinorGridAlpha', 0.10, 'Layer', 'top');
    grid(ax, 'on');
    hold(ax, 'on');
    try, ax.TitleFontWeight = 'bold'; catch, end
end
