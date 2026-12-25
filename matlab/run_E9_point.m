function row = run_E9_point(P, nInj, nGen, nHalt)
%RUN_E9_POINT  One physical-layer setting (same method as run_E9_sensitivity).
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
