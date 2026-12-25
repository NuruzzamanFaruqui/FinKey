function R = run_E4(P)
%RUN_E4  Can a copied signal pass as real power? (attacker A5)
%   Simulates P.E4trials signal-injection attempts with random logic level,
%   driver resistance and current limit, plus genuine FinKeys with component
%   tolerances, through the circuit-level Fin Pin model.
rng(P.seed + 4);
tic;
dt = 10e-6;
t = 0:dt:15e-3;
on = fk_test_schedule(P, t);
chunk = 1e5;
nCh = max(1, round(P.E4trials / chunk));
passA = 0;  minVA = [];
for k = 1:nCh
    src.V = P.injV(1) + diff(P.injV) * rand(chunk, 1);
    src.R = exp(log(P.injR(1)) + diff(log(P.injR)) * rand(chunk, 1));
    src.Ilim = P.injIlim(1) + diff(P.injIlim) * rand(chunk, 1);
    src.conn = true(1, numel(t));
    o = fk_pin_sim(P, t, src, on, false);
    passA = passA + sum(o.pass);
    minVA = [minVA; o.minV(1:min(end, 20000))]; %#ok<AGROW>
end
% genuine FinKeys with tolerances
nG = 1e5;
g.V = 3.2 + 0.2 * rand(nG, 1);
g.R = 0.3 + 0.7 * rand(nG, 1);
g.Ilim = 0.3 + 0.3 * rand(nG, 1);
g.conn = true(1, numel(t));
og = fk_pin_sim(P, t, g, on, false);
R.n_attack = nCh * chunk;
R.pass_attack = passA;
R.n_genuine = nG;
R.pass_genuine = sum(og.pass);
R.firstPG_ms = [min(og.firstPG), median(og.firstPG), max(og.firstPG)] * 1e3;
R.minV_attack = minVA;
R.minV_genuine = og.minV;
% ROC over the pulse-voltage threshold
th = linspace(0, 3.5, 351);
R.roc_th = th;
R.roc_far = arrayfun(@(x) mean(minVA >= x), th);
R.roc_tpr = arrayfun(@(x) mean(og.minV >= x), th);
R.seconds = toc;

% ---------- traces for Fig. 3: one genuine key vs one injected copy ----------
dt2 = 5e-6;
t2 = 0:dt2:40e-3;
on2 = fk_test_schedule(P, t2, 0.7e-3);
conn = t2 >= 2e-3;
bounce = t2 >= 2e-3 & t2 < 3.2e-3;                 % contact bounce on insertion
rb = rand(size(t2)) < 0.5;
conn(bounce) = rb(bounce);
s1.V = 3.3; s1.R = 0.5; s1.Ilim = 0.5; s1.conn = conn;
s2.V = 3.3; s2.R = 25;  s2.Ilim = 0.025; s2.conn = t2 >= 2e-3;
o1 = fk_pin_sim(P, t2, s1, on2, true);
o2 = fk_pin_sim(P, t2, s2, on2, true);
% button presses on a button pin (genuine key presses 3 times)
press = (t2 > 14e-3 & t2 < 18e-3) | (t2 > 22e-3 & t2 < 26e-3) | (t2 > 30e-3 & t2 < 34e-3);
b1 = s1; b1.conn = press;
b2 = s2; b2.conn = press;
Pb = P;  Pb.Cdec = 100e-9;                    % button lines carry no bulk decoupling
ob1 = fk_pin_sim(Pb, t2, b1, press, true);   % button line loaded while pressed
ob2 = fk_pin_sim(Pb, t2, b2, press, true);
R.trace.t = t2;  R.trace.testOn = on2;
R.trace.genuine = struct('V', o1.V, 'I', o1.I, 'Isrc', o1.Isrc, 'pg', o1.pg, 'conn', s1.conn, ...
    'btnV', ob1.V, 'btnReg', press_registered(ob1.V, press, P, dt2));
R.trace.attack  = struct('V', o2.V, 'I', o2.I, 'Isrc', o2.Isrc, 'pg', o2.pg, 'conn', s2.conn, ...
    'btnV', ob2.V, 'btnReg', press_registered(ob2.V, press, P, dt2));
R.trace.press = press;
fprintf('E4: injected %d/%d passed, genuine %d/%d passed (%.0f s)\n', ...
    R.pass_attack, R.n_attack, R.pass_genuine, R.n_genuine, R.seconds);
end

function reg = press_registered(V, press, P, dt)
% A press registers once the loaded button line holds >= Vgood for 1 ms.
ok = (V >= P.Vgood) & press;
n = round(1e-3 / dt);
run = zeros(size(ok));
for k = 2:numel(ok)
    run(k) = (run(k - 1) + 1) * ok(k);
end
reg = run >= n;
end
