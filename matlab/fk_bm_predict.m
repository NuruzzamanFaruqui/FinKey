function next = fk_bm_predict(s, nNext)
%FK_BM_PREDICT  Fit the shortest LFSR to bit vector s (Berlekamp-Massey) and
%   predict the next nNext bits. The best linear predictor of any bit stream.
s = logical(s(:)');
[Cp, L] = fk_bm(s);
buf = [s, false(1, nNext)];
n = numel(s);
for k = n+1:n+nNext
    if L == 0
        buf(k) = false;
    else
        buf(k) = mod(sum(Cp(2:L+1) & buf(k-1:-1:k-L)), 2) == 1;
    end
end
next = buf(n+1:end);
end
