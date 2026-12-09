function R = run_E1(P)
%RUN_E1  Digital attacks A1-A4 and A6 against FinKey and baselines B1, B2.
%   A5 (physical signal injection) is run separately in run_E4.
rng(P.seed);
tic;
H = 5000;                        % honest transactions observed by the attacker
W = P.window;
chunk = 1e6;
nCh = max(1, round(P.E1attempts / chunk));

% ---------------- FinKey: pool, honest traffic, bank ----------------
pool = otp_pool(P.poolSize, P);
[Mh, th, cnt] = honest_traffic(pool, H, P);
bank = commit_honest(pool, Mh, th, cnt, W);
R.honest_all_committed = all(bank.pool.used(1:H));

% in-flight honest packets for the next W codes (not yet processed)
[M0, t0] = honest_traffic(pool, W, P, H);

S = struct('name', {}, 'n', {}, 's', {});
% A1 replay
s = 0;
for k = 1:nCh
    idx = randi(H, 1, chunk);
    s = s + sum(fk_bank_verify(bank, Mh(:, idx), idx, th(idx), true(1, chunk)));
end
S(1) = struct('name', 'A1 Replay', 'n', nCh * chunk, 's', s);
% A2 forgery with tag guessing
s = 0;
for k = 1:nCh
    [M, c] = forged_msgs(H, W, chunk);
    s = s + sum(fk_bank_verify(bank, M, c, fk_attacker_rand(chunk)', true(1, chunk)));
end
S(2) = struct('name', 'A2 Signal forger', 'n', nCh * chunk, 's', s);
% A3 predictor (Berlekamp-Massey linear predictor on all past key bits)
[s3, n3, acc3] = predictor_attack_finkey(pool, H);
S(3) = struct('name', 'A3 Learned predictor', 'n', n3, 's', s3);
R.A3_bit_accuracy_finkey = acc3;
% A4 host malware, post-tag in-flight tampering with key guessing
s = 0;
for k = 1:nCh
    s = s + sum(inflight_attack(bank, M0, t0, H, W, chunk, fk_attacker_rand(chunk)'));
end
S(4) = struct('name', 'A4 Host malware', 'n', nCh * chunk, 's', s);
R.A4_pretag_shown_on_display = 1.0;   % FinKey shows exactly what it tags
% A6 omniscient: thirds of tag guessing, key guessing, and past-key reuse
s = 0;
for k = 1:nCh
    n1 = floor(chunk / 3);
    [M, c] = forged_msgs(H, W, n1);
    s = s + sum(fk_bank_verify(bank, M, c, fk_attacker_rand(n1)', true(1, n1)));
    s = s + sum(inflight_attack(bank, M0, t0, H, W, n1, fk_attacker_rand(n1)'));
    n3b = chunk - 2 * n1;
    [M, c] = forged_msgs(H, W, n3b);
    kp = randi(H, 1, n3b);                       % reuse a known past key
    tg = mac_poly(M, pool.a(kp), pool.b(kp));
    s = s + sum(fk_bank_verify(bank, M, c, tg, true(1, n3b)));
end
S(6) = struct('name', 'A6 Omniscient AI', 'n', nCh * chunk, 's', s);
S(5) = struct('name', 'A5 Signal injector', 'n', NaN, 's', NaN);  % from run_E4
R.finkey = S;

% ---------------- Baseline B1: static key ----------------
nb = 1e6;  nk = 1e4;
p1.a = repmat(fk_secure_rand(1), P.poolSize, 1);
p1.b = repmat(fk_secure_rand(1), P.poolSize, 1);
p1.used = false(P.poolSize, 1);  p1.n = P.poolSize;
[Mb, tb, cb] = honest_traffic(p1, H, P);
b1 = commit_honest(p1, Mb, tb, cb, W);
B1 = baseline_common(b1, Mb, tb, H, W, nb, nk);
B1.A3 = [NaN NaN];                                  % no code sequence to predict
B1.A6 = forge_with_known_keys(b1, H, W, nk, p1.a(1), p1.b(1));
R.B1 = B1;

% ---------------- Baseline B2: LCG rolling code ----------------
[p2, x2] = fk_lcg_pool(P.poolSize, P, 987654321);
[Mb, tb, cb] = honest_traffic(p2, H, P);
b2 = commit_honest(p2, Mb, tb, cb, W);
B2 = baseline_common(b2, Mb, tb, H, W, nb, nk);
% A3: recover the LCG state from the last output of code e-1, predict code e
hit = 0;  n2 = H - 8;
for e = 9:H
    y = fk_lcg_next(x2(4 * (e - 1)), 4);
    M30 = uint64(2^30 - 1);
    ap = fk_red(bitshift(y(1), 30) + bitand(y(2), M30));
    bp = fk_red(bitshift(y(3), 30) + bitand(y(4), M30));
    if ap == 0, ap = uint64(1); end
    hit = hit + (ap == p2.a(e) && bp == p2.b(e));
end
B2.A3 = [n2 hit];
% A6: seed is a past secret, so every future key is known
ac = p2.a(H + 1);  bc = p2.b(H + 1);
B2.A6 = forge_with_known_keys(b2, H, 1, nk, ac, bc);
R.B2 = B2;
R.seconds = toc;
end

% ======================================================================
function [M, t, c] = honest_traffic(pool, n, P, offset)
if nargin < 4, offset = 0; end
c = offset + (1:n);
amt = round(exp(P.amountMu + P.amountSig * randn(1, n)) * 100);
amt = min(amt, 1e9);
high = amt >= P.highValue * 100;
M = fk_encode(42 * ones(1, n), randi(1e6, 1, n), amt, c, 1.7e12 + c * 1000, high);
t = mac_poly(M, pool.a(c), pool.b(c));
end

function bank = commit_honest(pool, M, t, c, W)
bank.pool = pool;  bank.last = 0;  bank.window = W;  bank.gatePowered = true;
for k = 1:numel(c)
    ok = fk_bank_verify(bank, M(:, k), c(k), t(k), true);
    if ok
        bank.pool.used(c(k)) = true;
        bank.last = c(k);
    end
end
end

function [M, c] = forged_msgs(H, W, n)
c = H + randi(W, 1, n);
M = fk_encode(42 * ones(1, n), randi(1e6, 1, n), randi([1 1e9], 1, n), c, ...
              1.8e12 + (1:n), zeros(1, n));
end

function ok = inflight_attack(bank, M0, t0, H, W, n, aGuess)
% Intercept an honest packet in flight, redirect it to the attacker's payee
% with a larger amount, and adjust the tag using a guessed key a.
k = randi(W, 1, n);
M = M0(:, k);  t = t0(k);
Mp = M;
Mp(2, :) = uint64(999999);                          % attacker payee
Mp(3, :) = M(3, :) + uint64(100000);                % + $1,000
D = fk_submod(Mp, M);
tp = fk_addmod(t, mac_poly(D, aGuess, zeros(1, n, 'uint64')));
ok = fk_bank_verify(bank, Mp, H + k, tp, true(1, n));
end

function [hit, n, acc] = predictor_attack_finkey(pool, H)
% For every code e, fit the best linear predictor to the bits of the
% previous 8 codes and predict code e's key bits exactly.
hit = 0;  n = 0;  correct = 0;  total = 0;
Ba = fk_bits61(pool.a(1:H));  Bb = fk_bits61(pool.b(1:H));
bitsPerCode = [Ba; Bb];                              % 122-by-H
for e = 9:H
    win = bitsPerCode(:, e - 8:e - 1);
    pred = fk_bm_predict(win(:)', 122);
    truth = bitsPerCode(:, e)';
    correct = correct + sum(pred == truth);
    total = total + 122;
    hit = hit + all(pred == truth);
    n = n + 1;
end
acc = correct / total;
end

function B = baseline_common(bank, Mb, tb, H, W, nb, nk)
idx = randi(H, 1, nb);
B.A1 = [nb, sum(fk_bank_verify(bank, Mb(:, idx), idx, tb(idx), true(1, nb)))];
[M, c] = forged_msgs(H, W, nb);
B.A2 = [nb, sum(fk_bank_verify(bank, M, c, fk_attacker_rand(nb)', true(1, nb)))];
% A4: malware changes the request before signing; with no trusted display
% the device signs the tampered transaction itself.
c = H + ones(1, nk);
M = fk_encode(42 * ones(1, nk), 999999 * ones(1, nk), 100000 * ones(1, nk), ...
              c, 1.9e12 + (1:nk), zeros(1, nk));
tg = mac_poly(M, bank.pool.a(c), bank.pool.b(c));
B.A4 = [nk, sum(fk_bank_verify(bank, M, c, tg, true(1, nk)))];
B.A5 = [NaN NaN];   % no physical check: a software approval is enough
end

function r = forge_with_known_keys(bank, H, W, nk, a, b)
c = H + randi(W, 1, nk);
M = fk_encode(42 * ones(1, nk), 999999 * ones(1, nk), randi([1 1e9], 1, nk), ...
              c, 2.0e12 + (1:nk), zeros(1, nk));
tg = mac_poly(M, repmat(a, 1, nk), repmat(b, 1, nk));
r = [nk, sum(fk_bank_verify(bank, M, c, tg, true(1, nk)))];
end
