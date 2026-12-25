function [Cp, L] = fk_bm(s)
%FK_BM  Berlekamp-Massey over GF(2): shortest LFSR generating bit vector s.
%   Returns connection polynomial Cp (1-by-L+1, Cp(1) = 1) and length L.
s = logical(s(:)');
n = numel(s);
Cp = false(1, n + 1);  Cp(1) = true;
B  = false(1, n + 1);  B(1) = true;
L = 0;  m = 1;
for k = 1:n
    d = s(k);
    if L > 0
        d = xor(d, mod(sum(Cp(2:L+1) & s(k-1:-1:k-L)), 2) == 1);
    end
    if d
        T = Cp;
        Cp(m+1:end) = xor(Cp(m+1:end), B(1:end-m));
        if 2 * L <= k - 1
            L = k - L;  B = T;  m = 1;
        else
            m = m + 1;
        end
    else
        m = m + 1;
    end
end
Cp = Cp(1:L+1);
end
