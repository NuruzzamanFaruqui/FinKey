function pool = otp_pool(n, P)
%OTP_POOL  Build a FinKey one-time code pool and the bank's mirror copy.
%   Each code i holds MAC keys a(i), b(i) and a random button pattern.
%   All values come from the cryptographic source, generated at issuance.
pool.a = fk_secure_rand(n);
pool.b = fk_secure_rand(n);
pool.a(pool.a == 0) = uint64(1);            % a = 0 would ignore the message
r = fk_secure_rand(n * P.nPress);
pool.pattern = reshape(uint8(mod(r, uint64(P.nButtons))) + 1, n, P.nPress);
pool.used = false(n, 1);
pool.n = n;
end
