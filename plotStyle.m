function S = plotStyle()
%PLOTSTYLE Shared colors and fonts so every figure looks consistent.
%   S.colors  : palette for static (light) figures, one row per body
%   S.dark    : palette for the dark animation window
    S.font      = 'Helvetica';
    S.fs        = 11;
    S.bg        = [1 1 1];
    S.text      = [0.15 0.16 0.20];
    S.grid      = [0.45 0.45 0.50];
    S.captionBg = [0.94 0.96 0.98];
    S.colors    = [0.12 0.36 0.65;    % blue
                   0.90 0.40 0.12;    % orange
                   0.15 0.60 0.45;    % green
                   0.58 0.34 0.72;    % purple
                   0.80 0.62 0.05;    % gold
                   0.35 0.35 0.40];   % gray

    S.dark.bg        = [0.06 0.07 0.10];
    S.dark.axes      = [0.02 0.03 0.06];
    S.dark.text      = [0.88 0.90 0.95];
    S.dark.grid      = [0.45 0.50 0.60];
    S.dark.captionBg = [0.12 0.14 0.19];
    S.dark.colors    = [1.00 0.80 0.30;   % star-like gold
                        0.35 0.75 1.00;   % sky blue
                        1.00 0.50 0.45;   % coral
                        0.55 0.90 0.60;   % mint
                        0.80 0.65 1.00;   % lavender
                        0.90 0.90 0.90];  % white
end
