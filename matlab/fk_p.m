function p = fk_p()
%FK_P  The MAC field prime p = 2^61 - 1 (a Mersenne prime), as uint64.
p = bitshift(uint64(1), 61) - uint64(1);
end
