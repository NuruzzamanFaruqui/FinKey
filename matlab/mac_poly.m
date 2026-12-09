function t = mac_poly(M, a, b)
%MAC_POLY  One-time polynomial MAC (Wegman-Carter) over GF(2^61 - 1).
%   t = ( sum_{j=1..L} M(j,:) .* a.^j + b ) mod p
%   M : L-by-N uint64 message blocks (each < p)
%   a, b : 1-by-N uint64 one-time keys (each < p), never reused.
L = size(M, 1);
a = reshape(a, 1, []);  b = reshape(b, 1, []);
acc = zeros(1, size(M, 2), 'uint64');
for j = L:-1:1                      % Horner: acc = (acc + m_j) * a
    acc = fk_mulmod(fk_addmod(acc, M(j, :)), a);
end
t = fk_addmod(acc, b);
end
