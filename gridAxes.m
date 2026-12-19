function ax = gridAxes(fig, r, c, nr, nc, rs, cs)
%GRIDAXES Axes in cell (r,c) of an nr x nc grid, leaving room for the headline
%   (top) and caption (bottom) added by newFigure. rs/cs let an axes span
%   several rows/columns. Example: gridAxes(fig, 1, 1, 2, 2, 2, 1) is the
%   whole left column of a 2 x 2 grid.
    if nargin < 6, rs = 1; cs = 1; end
    Lm = 0.08; Rm = 0.97; Bm = 0.27; Tm = 0.87; gx = 0.08; gy = 0.12;
    w = (Rm - Lm - (nc - 1) * gx) / nc;
    h = (Tm - Bm - (nr - 1) * gy) / nr;
    x    = Lm + (c - 1) * (w + gx);
    yTop = Tm - (r - 1) * (h + gy);
    W = cs * w + (cs - 1) * gx;
    H = rs * h + (rs - 1) * gy;
    ax = axes('Parent', fig, 'Position', [x, yTop - H, W, H]);
    styleAxes(ax);
end
