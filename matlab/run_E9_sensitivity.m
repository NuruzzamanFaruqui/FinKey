function R = run_E9_sensitivity(P, nInj, nGen, nHalt)
%RUN_E9_SENSITIVITY  One-at-a-time sensitivity of the physical layer.
%   For each value of Vgood, Rtest, Cdec and testOn (others at default):
%     - injected signals that pass power-good (attacker A5 ranges)
%     - genuine FinKeys (with tolerances) that pass
%     - maximum and median time to halt after key removal
%   Also reruns E8 (window x packet loss desynchronization).
if nargin < 1 || isempty(P), P = finkey_params(); end
if nargin < 2, nInj = 1e5; end
if nargin < 3, nGen = 1e4; end
if nargin < 4, nHalt = 1e3; end
tic;
sweeps = { 'Vgood',  [2.6 3.0 3.1];
           'Rtest',  [22 33 47];
           'Cdec',   [4.7e-6 10e-6 22e-6];
           'testOn', [0.4e-3 0.5e-3 1.0e-3] };
R.sweeps = sweeps;
R.rows = {};
for s = 1:size(sweeps, 1)
    name = sweeps{s, 1};
    for v = sweeps{s, 2}
        Q = P;  Q.(name) = v;
        rng(P.seed + 900 + s);
        row = one_setting(Q, nInj, nGen, nHalt);
        row.param = name;  row.value = v;
        R.rows{end + 1} = row;
        fprintf('E9 %-7s = %-9g inj %d/%d  gen %d/%d  halt med %.1f max %.1f us  minV inj<=%.3f gen>=%.3f\n', ...
            name, v, row.inj_pass, row.inj_n, row.gen_pass, row.gen_n, ...
            row.halt_med_us, row.halt_max_us, row.minV_inj_max, row.minV_gen_min);
    end
end
R.E8 = run_E8(P);
R.seconds = toc;
if ~exist('results', 'dir'), mkdir results; end
save(fullfile('results', 'finkey_E9_sensitivity.mat'), 'R');
fprintf('E9 done in %.0f s\n', R.seconds);
end

function row = one_setting(P, nInj, nGen, nHalt)
dt = 10e-6;
t = 0:dt:15e-3;
on = fk_test_schedule(P, t);
% injected signals, same ranges as E4
chunk = min(nInj, 1e5);  nCh = max(1, round(nInj / chunk));
passA = 0;  maxMinV = -inf;
for k = 1:nCh
    src.V = P.injV(1) + diff(P.injV) * rand(chunk, 1);
    src.R = exp(log(P.injR(1)) + diff(log(P.injR)) * rand(chunk, 1));
    src.Ilim = P.injIlim(1) + diff(P.injIlim) * rand(chunk, 1);
    src.conn = true(1, numel(t));
    o = fk_pin_sim(P, t, src, on, false);
    passA = passA + sum(o.pass);
    maxMinV = max(maxMinV, max(o.minV));
end
% genuine keys, same tolerances as E4
g.V = 3.2 + 0.2 * rand(nGen, 1);
g.R = 0.3 + 0.7 * rand(nGen, 1);
g.Ilim = 0.3 + 0.3 * rand(nGen, 1);
g.conn = true(1, numel(t));
og = fk_pin_sim(P, t, g, on, false);
% key removal, same method as E5
dt2 = 0.5e-6;  t2 = 0:dt2:0.6e-3 + 2 * P.testOn;  tr = 0.1e-3;
h.V = 3.2 + 0.2 * rand(nHalt, 1);
h.R = 0.3 + 0.7 * rand(nHalt, 1);
h.Ilim = 0.3 + 0.3 * rand(nHalt, 1);
h.conn = t2 < tr;
halt = [];
nb = 10;  per = nHalt / nb;
for b = 1:nb
    idx = (b - 1) * per + (1:per);
    s.V = h.V(idx); s.R = h.R(idx); s.Ilim = h.Ilim(idx); s.conn = h.conn;
    on2 = fk_test_schedule(P, t2, rand * P.testPeriod);
    Gs = 1 ./ s.R;  Gq = 1 / P.Rpd + 1 / P.Rdomain;
    init.V0 = s.V .* Gs ./ (Gs + Gq);  init.pg0 = true(per, 1);
    o2 = fk_pin_sim(P, t2, s, on2, false, init);
    halt = [halt; (o2.lastPGoff - tr) * 1e6]; %#ok<AGROW>
end
row.inj_pass = passA;  row.inj_n = nCh * chunk;
row.gen_pass = sum(og.pass);  row.gen_n = nGen;
row.halt_med_us = median(halt, 'omitnan');
row.halt_max_us = max(halt);
row.minV_inj_max = maxMinV;
row.minV_gen_min = min(og.minV);
row.param = '';  row.value = NaN;
end
