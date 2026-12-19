function acc = accelerations(pos, mass, G, soft)
%ACCELERATIONS Gravitational acceleration on every body (vectorized).
%   pos  : N x d positions        mass : N x 1 masses
%   G    : gravitational constant soft : Plummer softening length (0 = none)
%   acc  : N x d accelerations
%   Cost is O(N^2): every pair is evaluated. Needs implicit expansion (R2016b+).
    N = size(pos, 1);
    d = size(pos, 2);
    % r(i,j,:) = pos(j,:) - pos(i,:)
    r  = permute(pos, [3 1 2]) - permute(pos, [1 3 2]);
    d2 = sum(r.^2, 3) + soft^2;          % squared (softened) distances
    w  = d2 .^ (-1.5);
    w(1:N+1:end) = 0;                    % no self-force on the diagonal
    acc = reshape(sum((G * mass(:)') .* w .* r, 2), N, d);
end
