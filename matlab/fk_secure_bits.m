function bits = fk_secure_bits(n)
%FK_SECURE_BITS  n random bits (uint8 0/1) from java.security.SecureRandom.
persistent sr
if isempty(sr), sr = java.security.SecureRandom(); end
nw = ceil(n / 32);
w = zeros(nw, 1);
for k = 1:nw
    w(k) = mod(double(sr.nextInt()), 2^32);
end
B = zeros(32, nw, 'uint8');
for j = 1:32
    B(j, :) = uint8(bitget(uint32(w), j));
end
bits = B(:);
bits = bits(1:n);
end
