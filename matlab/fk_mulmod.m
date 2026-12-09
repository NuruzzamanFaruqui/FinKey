function z = fk_mulmod(x, y)
%FK_MULMOD  Exact (x .* y) mod (2^61 - 1) for uint64 arrays with x, y < p.
%   Operands are split into 31-bit halves so no intermediate exceeds 2^64
%   (MATLAB uint64 arithmetic saturates rather than wraps).
M31 = uint64(2^31 - 1);
M30 = uint64(2^30 - 1);
xh = bitshift(x, -31);  xl = bitand(x, M31);
yh = bitshift(y, -31);  yl = bitand(y, M31);
t1  = uint64(2) .* xh .* yh;                       % xh*yh*2^62 = 2*xh*yh (mod p)
mid = xh .* yl + xl .* yh;                         % < 2^62
t2  = bitshift(mid, -30) + bitshift(bitand(mid, M30), 31); % mid*2^31 (mod p)
t3  = xl .* yl;                                    % < 2^62
z = fk_red(fk_red(t1 + t2) + fk_red(t3));
end
