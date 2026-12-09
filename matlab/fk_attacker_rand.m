function v = fk_attacker_rand(n)
%FK_ATTACKER_RAND  n uniform guesses in [0, 2^61 - 1) from the attacker's own
%   generator (MATLAB RNG). The attacker never sees the FinKey's source.
hi = uint64(randi([0, 2^30 - 1], n, 1));
lo = uint64(randi([0, 2^31 - 1], n, 1));
v = fk_red(bitshift(hi, 31) + lo);
end
