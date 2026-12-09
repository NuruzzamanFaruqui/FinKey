function z = fk_red(z)
%FK_RED  Reduce uint64 values z < 2^64 modulo p = 2^61 - 1.
p = fk_p();
z = bitand(z, p) + bitshift(z, -61);
z = bitand(z, p) + bitshift(z, -61);
k = z >= p;
z(k) = z(k) - p;
end
