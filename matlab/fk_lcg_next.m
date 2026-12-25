function y = fk_lcg_next(s, k)
%FK_LCG_NEXT  Attacker's state recovery for B2: given one observed 31-bit
%   LCG output s, compute the next k outputs exactly.
A = uint64(1103515245);  Cc = uint64(12345);  mask = uint64(2^31 - 1);
y = zeros(k, 1, 'uint64');
for j = 1:k
    s = bitand(A * uint64(s) + Cc, mask);
    y(j) = s;
end
end
