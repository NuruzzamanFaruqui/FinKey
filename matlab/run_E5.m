function R = run_E5(P)
%RUN_E5  Does removing a key stop everything?
%   (a) Circuit level: a powered FinKey is pulled at a random moment
%       (random test-load phase, tolerances); measure time to power-good low.
%   (b) Protocol level: the key is pulled at a random step of a transaction;
%       count transactions that still produce a tag afterwards.
rng(P.seed + 5);
N = P.E5trials;
dt = 0.5e-6;
t = 0:dt:0.6e-3;
tr = 0.1e-3;                                  % removal instant
src.V = 3.2 + 0.2 * rand(N, 1);
src.R = 0.3 + 0.7 * rand(N, 1);
src.Ilim = 0.3 + 0.3 * rand(N, 1);
src.conn = t < tr;
rand;  % advances the random stream so results match the published run
R.halt_us = [];
nb = 10;  per = N / nb;
for b = 1:nb
    idx = (b - 1) * per + (1:per);
    s.V = src.V(idx); s.R = src.R(idx); s.Ilim = src.Ilim(idx); s.conn = src.conn;
    on = fk_test_schedule(P, t, rand * P.testPeriod);
    Gs = 1 ./ s.R;  Gq = 1 / P.Rpd + 1 / P.Rdomain;
    init.V0 = s.V .* Gs ./ (Gs + Gq);  init.pg0 = true(per, 1);
    o = fk_pin_sim(P, t, s, on, false, init);
    R.halt_us = [R.halt_us; (o.lastPGoff - tr) * 1e6];
end
R.halt_stats_us = [min(R.halt_us), median(R.halt_us), prctile(R.halt_us, 99), max(R.halt_us)];
R.never_halted = sum(isnan(R.halt_us));

% (b) protocol level with the real Fin Domain state machine
evs = [{'key_in', 'pg_up', 'pwd_ok'}, repmat({'press_ok'}, 1, P.nPress), {'sign', 'sent'}];
tagsAfter = 0;
for k = 1:N
    r = randi(numel(evs));                    % key pulled before event r
    s = 0;  pr = 0;  powered = true;
    for j = 1:numel(evs)
        if j == r
            [s, pr] = fk_fsm_step(s, pr, 'key_out', P.nPress, false);
            powered = false;
        end
        [s, pr, out] = fk_fsm_step(s, pr, evs{j}, P.nPress, powered);
        if out == 1 && ~powered, tagsAfter = tagsAfter + 1; end
    end
end
R.protocol_trials = N;
R.tags_after_removal = tagsAfter;

% trace for Fig. 6a
t3 = 0:0.2e-6:0.25e-3;
s3.V = 3.3; s3.R = 0.5; s3.Ilim = 0.5; s3.conn = t3 < 0.05e-3;
Gs = 1 / 0.5;  Gq = 1 / P.Rpd + 1 / P.Rdomain;
init.V0 = 3.3 * Gs / (Gs + Gq);  init.pg0 = true;
o3 = fk_pin_sim(P, t3, s3, false(size(t3)), true, init);
R.trace.t = t3;  R.trace.V = o3.V;  R.trace.pg = o3.pg;  R.trace.tr = 0.05e-3;
fprintf('E5: median halt %.1f us, max %.1f us, tags after removal %d/%d\n', ...
    R.halt_stats_us(2), R.halt_stats_us(4), tagsAfter, N);
end
