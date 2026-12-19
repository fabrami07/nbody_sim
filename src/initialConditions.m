function s = initialConditions(name)
%INITIALCONDITIONS Predefined systems (G = 1 units, 2-D).
%   name : 'kepler' | 'sunplanetjupiter' | 'figure8' | 'pythagorean'
%   s    : struct with pos, vel, mass, G, soft, T (suggested run time), name
    s.name = name;
    s.G    = 1;
    s.soft = 0;

    switch lower(name)
        case 'kepler'
            % Light planet on an ellipse around a heavy star.
            s.mass = [1; 1e-3];
            s.pos  = [0 0; 1 0];
            s.vel  = [0 0; 0 0.8];
            mu  = s.G * sum(s.mass);                  % reduced two-body problem
            epsE = 0.8^2 / 2 - mu / 1;                 % specific orbital energy
            a   = -mu / (2 * epsE);                    % semi-major axis
            s.T = 2 * pi * sqrt(a^3 / mu);            % one orbital period

        case 'sunplanetjupiter'
            % Sun, an Earth-like planet (r = 1) and a Jupiter-like planet (r = 5.2),
            % both on circular orbits. Planet masses in units of the Sun's mass.
            s.mass = [1; 3e-6; 9.5e-4];
            s.pos  = [0 0; 1 0; 5.2 0];
            s.vel  = [0 0; 0 sqrt(1/1); 0 sqrt(1/5.2)];
            s.T    = 100 * 2 * pi;                    % about 100 inner-planet orbits

        case 'figure8'
            % Chenciner & Montgomery (2000) figure-eight orbit, equal masses.
            s.mass = [1; 1; 1];
            p1 = [-0.97000436,  0.24308753];
            v3 = [-0.93240737, -0.86473146];
            s.pos  = [p1; -p1; 0 0];
            s.vel  = [-v3/2; -v3/2; v3];
            s.T    = 6.32591398;                      % period of the orbit

        case 'pythagorean'
            % Burrau's Pythagorean three-body problem: masses 3, 4, 5 at rest
            % at the corners of a 3-4-5 triangle. Famously chaotic.
            s.mass = [3; 4; 5];
            s.pos  = [1 3; -2 -1; 1 -1];
            s.vel  = zeros(3, 2);
            s.soft = 0.05;   % unsoftened, the near-collisions break a fixed timestep
            s.T    = 60;

        otherwise
            error('Unknown system "%s"', name);
    end

    % Move to the center-of-mass frame so the system does not drift.
    m = s.mass(:);
    s.pos = s.pos - (m' * s.pos) / sum(m);
    s.vel = s.vel - (m' * s.vel) / sum(m);
end
