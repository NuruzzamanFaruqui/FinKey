function v = fk_from_bits61(B)
%FK_FROM_BITS61  Inverse of fk_bits61: 61-by-N logical -> 1-by-N uint64.
v = zeros(1, size(B, 2), 'uint64');
for j = 1:61
    v = v + uint64(B(j, :)) .* bitshift(uint64(1), j - 1);
end
v = fk_red(v);
end
