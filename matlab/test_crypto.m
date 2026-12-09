function T = test_crypto()
%TEST_CRYPTO  Unit tests for the crypto core. Returns a struct of results.
P = finkey_params();
p = fk_p();
rng(1);
T = struct();

% 1. Modular multiply matches exact big-integer arithmetic
n = 2000;
x = fk_attacker_rand(n);  y = fk_attacker_rand(n);
z = fk_mulmod(x, y);
try
    zs = mod(sym(x) .* sym(y), sym(p));
    ok = all(isAlways(sym(z) == zs));
catch
    % no Symbolic Math Toolbox: check with exact double where it fits
    xs = mod(x, uint64(2^26)); ys = mod(y, uint64(2^26));
    ok = all(fk_mulmod(xs, ys) == uint64(double(xs) .* double(ys)));
end
T.mulmod_exact = ok;

% 2. Honest packets verify, reuse is rejected, any change is rejected
pool = otp_pool(200, P);
bank.pool = pool; bank.last = 0; bank.window = P.window; bank.gatePowered = true;
c = 1:5;
M = fk_encode(1001*ones(1,5), [7 8 9 10 11], [500 1200 99 75000 3000], c, 1e12+c, [0 0 0 1 0]);
t = mac_poly(M, pool.a(c), pool.b(c));
okHonest = fk_bank_verify(bank, M, c, t, [false false false true false]);
T.honest_accept = all(okHonest);

bank.pool.used(c) = true; bank.last = 5;
T.replay_reject = ~any(fk_bank_verify(bank, M, c, t, true(1,5)));

bank.pool.used(:) = false; bank.last = 0;
M2 = M; M2(2, :) = M2(2, :) + 1;                 % change the payee
T.tamper_reject = ~any(fk_bank_verify(bank, M2, c, t, true(1,5)));

bank.gatePowered = false;
T.unpowered_reject = ~any(fk_bank_verify(bank, M, c, t, true(1,5)));

bank.gatePowered = true;
T.highvalue_needs_confirm = ~fk_bank_verify(bank, M(:,4), 4, t(4), false);

% 3. Pool statistics: values look uniform over [0, p)
big = otp_pool(5000, P);
u = double(big.a) / double(p);
[~, T.uniform_pvalue] = kstest(u, 'CDF', makedist('Uniform'));
T.pattern_counts = accumarray(double(big.pattern(:)), 1)';

T.all_pass = T.mulmod_exact && T.honest_accept && T.replay_reject && ...
    T.tamper_reject && T.unpowered_reject && T.highvalue_needs_confirm && ...
    T.uniform_pvalue > 0.001;
fprintf('test_crypto: all_pass = %d\n', T.all_pass);
disp(T);
end
