function E = totalEnergy(pos, vel, mass, G, soft)
%TOTALENERGY Kinetic + potential energy (should be conserved).
    N = size(pos, 1);
    m = mass(:);
    r = permute(pos, [3 1 2]) - permute(pos, [1 3 2]);
    D = sqrt(sum(r.^2, 3) + soft^2);
    D(1:N+1:end) = Inf;                  % exclude self-pairs
    pe = -0.5 * G * sum(sum((m * m') ./ D));   % 0.5 corrects double counting
    ke = 0.5 * sum(m .* sum(vel.^2, 2));
    E  = ke + pe;
end
