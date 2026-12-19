function out = integrate(pos, vel, mass, dt, nsteps, method, G, soft)
%INTEGRATE Evolve an N-body system with a fixed timestep.
%   method : 'euler' | 'leapfrog' | 'rk4'
%   Returns a struct with fields:
%     t   (nsteps+1 x 1)      times
%     pos (nsteps+1 x N x d)  positions at every step
%     E   (nsteps+1 x 1)      total energy
%     L   (nsteps+1 x 1)      z-angular momentum (2-D systems only)
    N = size(pos, 1);
    d = size(pos, 2);

    switch lower(method)
        case 'euler',    step = @stepEuler;
        case 'leapfrog', step = @stepLeapfrog;
        case 'rk4',      step = @stepRK4;
        otherwise, error('Unknown method "%s"', method);
    end

    P = zeros(nsteps + 1, N, d);
    E = zeros(nsteps + 1, 1);
    L = zeros(nsteps + 1, 1);
    P(1, :, :) = pos;
    E(1) = totalEnergy(pos, vel, mass, G, soft);
    L(1) = angMom(pos, vel, mass);

    for k = 1:nsteps
        [pos, vel] = step(pos, vel, mass, dt, G, soft);
        P(k + 1, :, :) = pos;
        E(k + 1) = totalEnergy(pos, vel, mass, G, soft);
        L(k + 1) = angMom(pos, vel, mass);
    end

    out = struct('t', (0:nsteps)' * dt, 'pos', P, 'E', E, 'L', L, ...
                 'method', method, 'dt', dt);
end

function L = angMom(pos, vel, mass)
    if size(pos, 2) == 2
        L = sum(mass(:) .* (pos(:,1) .* vel(:,2) - pos(:,2) .* vel(:,1)));
    else
        L = NaN;
    end
end

function [pos, vel] = stepEuler(pos, vel, mass, dt, G, soft)
% Explicit (forward) Euler: first order, not symplectic. Energy drifts.
    a   = accelerations(pos, mass, G, soft);
    pos = pos + dt * vel;
    vel = vel + dt * a;
end

function [pos, vel] = stepLeapfrog(pos, vel, mass, dt, G, soft)
% Kick-drift-kick leapfrog: second order, symplectic.
% (Recomputes the first acceleration each call for simplicity; caching the
%  last acceleration between steps would halve the cost.)
    a   = accelerations(pos, mass, G, soft);
    vel = vel + 0.5 * dt * a;            % half kick
    pos = pos + dt * vel;                % drift
    a   = accelerations(pos, mass, G, soft);
    vel = vel + 0.5 * dt * a;            % half kick
end

function [pos, vel] = stepRK4(pos, vel, mass, dt, G, soft)
% Classic fourth-order Runge-Kutta on the state (pos, vel).
    k1p = vel;
    k1v = accelerations(pos, mass, G, soft);
    k2p = vel + 0.5 * dt * k1v;
    k2v = accelerations(pos + 0.5 * dt * k1p, mass, G, soft);
    k3p = vel + 0.5 * dt * k2v;
    k3v = accelerations(pos + 0.5 * dt * k2p, mass, G, soft);
    k4p = vel + dt * k3v;
    k4v = accelerations(pos + dt * k3p, mass, G, soft);
    pos = pos + dt / 6 * (k1p + 2*k2p + 2*k3p + k4p);
    vel = vel + dt / 6 * (k1v + 2*k2v + 2*k3v + k4v);
end
