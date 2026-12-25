function [pool, x] = fk_lcg_pool(n, P, seed)
%FK_LCG_POOL  Baseline B2: a rolling-code pool whose keys come from a
%   linear congruential generator (glibc constants), as in many cheap
%   rolling-code systems. x holds the raw 31-bit outputs (4 per code).
A = uint64(1103515245);  Cc = uint64(12345);  mask = uint64(2^31 - 1);
x = zeros(4 * n, 1, 'uint64');
s = uint64(seed);
for k = 1:4 * n
    s = bitand(A * s + Cc, mask);
    x(k) = s;
end
X = reshape(x, 4, n);
M30 = uint64(2^30 - 1);
pool.a = fk_red(bitshift(X(1, :), 30) + bitand(X(2, :), M30))';
pool.b = fk_red(bitshift(X(3, :), 30) + bitand(X(4, :), M30))';
pool.a(pool.a == 0) = uint64(1);
pool.pattern = uint8(mod(repmat(X(1, :)', 1, P.nPress), uint64(P.nButtons))) + 1;
pool.used = false(n, 1);
pool.n = n;
end
