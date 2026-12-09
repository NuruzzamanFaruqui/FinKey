function v = fk_secure_rand(n)
%FK_SECURE_RAND  n uniform values in [0, 2^61 - 1) from the operating
%   system's cryptographic random source (java.security.SecureRandom).
%   Stands in for the FinKey's hardware True Random Number Generator (TRNG).
persistent sr
if isempty(sr), sr = java.security.SecureRandom(); end
p = fk_p();
v = zeros(n, 1, 'uint64');
k = 0;
M29 = uint64(2^29 - 1);
while k < n
    hi = uint64(mod(double(sr.nextInt()), 2^32));
    lo = uint64(mod(double(sr.nextInt()), 2^32));
    r  = bitor(bitshift(bitand(hi, M29), 32), lo);   % 61 random bits
    if r < p
        k = k + 1;
        v(k) = r;
    end
end
end
