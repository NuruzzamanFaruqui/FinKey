function B = fk_bits61(v)
%FK_BITS61  Expand uint64 values (< 2^61) to a 61-by-N logical bit matrix.
v = reshape(v, 1, []);
B = false(61, numel(v));
for j = 1:61
    B(j, :) = bitget(v, j) == 1;
end
end
