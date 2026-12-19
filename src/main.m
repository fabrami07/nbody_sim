% MAIN  Run the full N-body project, one experiment at a time.
%   Put this folder on the MATLAB path and run this file, or run any run_*.m
%   on its own. Set a flag below to false to skip an experiment.
%   Needs MATLAB R2017a or newer.
%
%   WHAT EACH FIGURE IS FOR
%   run_energy_comparison  Energy error of Euler / leapfrog / RK4. Shows why the
%                          choice of integrator matters for long runs.
%   run_convergence        Error vs. timestep on log-log axes. Verifies each
%                          integrator converges at its theoretical order.
%   run_figure8            Figure-eight orbit. Validates the whole code against a
%                          known periodic solution (+ interactive animation).
%   run_threebody          Sun, planet and Jupiter. A first real three-body
%                          problem, with conservation checks (+ animation).
%   run_chaos              Two nearly identical runs. Shows exponential
%                          divergence and estimates a Lyapunov exponent
%                          (+ animation with both runs).
%
%   CODE FILES
%   accelerations, totalEnergy, integrate, initialConditions   (the physics)
%   animate_orbit                                              (interactive player)
%   plotStyle, styleAxes, newFigure, gridAxes                  (shared look)

clear; close all; clc;

doEnergy      = true;
doConvergence = true;
doFigure8     = true;
doThreeBody   = true;
doChaos       = true;   % slowest (about a minute)

if doEnergy,      run_energy_comparison; end
if doConvergence, run_convergence;       end
if doFigure8,     run_figure8;           end
if doThreeBody,   run_threebody;         end
if doChaos,       run_chaos;             end

fprintf('\nDone. Animation windows open paused: press Play in each one.\n');
