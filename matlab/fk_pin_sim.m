function out = fk_pin_sim(P, t, src, testOn, keepTraces, init)
%FK_PIN_SIM  Circuit-level simulation of one Fin Pin node for N sources.
%
%   The pin node has the Fin Domain decoupling capacitance Cdec, a pull-down
%   Rpd, a switched test load Rtest, and the Fin Domain load Rdomain, which is
%   only drawn once power-good is asserted. A source is a Thevenin voltage V
%   with output resistance R and a current limit Ilim (a FinKey supplies up
%   to 0.5 A, a logic-level driver only a few tens of mA).
%
%   Power-good asserts only when the pin voltage stays above Vgood for Thold
%   AND the most recent test-load pulse drew at least Igood throughout.
%   It drops at once if the voltage falls below Vgood (brown-out comparator).
%
%   t      : 1-by-K time vector (uniform step)
%   src.V, src.R, src.Ilim : N-by-1 source parameters
%   src.conn : N-by-K or 1-by-K logical, source physically connected
%   testOn : 1-by-K logical, test load switched in
%   keepTraces : store V, I, pg traces (use for small N only)
%   init   : optional struct with V0 and pg0 (N-by-1) for a powered start

K = numel(t);
dt = t(2) - t(1);
N = numel(src.V);
Vs = src.V(:);  Rs = src.R(:);  Il = src.Ilim(:);
connRow = size(src.conn, 1) == 1;

V = zeros(N, 1);  pg = false(N, 1);  hold = zeros(N, 1);
testPassed = false(N, 1);  pulseOK = true(N, 1);
if nargin >= 6 && ~isempty(init)
    V = init.V0(:);  pg = init.pg0(:);  hold = P.Thold * double(pg);
    testPassed = pg;
end
everPG = pg;  firstPG = nan(N, 1);  firstPG(pg) = t(1);
minV = inf(N, 1);                       % min pin voltage during test pulses (t > 1 ms)
lastPGoff = nan(N, 1);

if keepTraces
    out.V = zeros(N, K);  out.I = zeros(N, K);  out.pg = false(N, K);
    out.Isrc = zeros(N, K);
end

for k = 1:K
    if connRow, c = src.conn(1, k) & true(N, 1); else, c = src.conn(:, k); end
    Gq = 1 / P.Rpd + testOn(k) / P.Rtest + double(pg) / P.Rdomain;  % load conductance
    % candidate: unclamped Thevenin source
    Gs = 1 ./ Rs;
    Veq = (Vs .* Gs) ./ (Gs + Gq);
    tau = P.Cdec ./ (Gs + Gq);
    Isrc_now = (Vs - V) .* Gs;
    clamp = Isrc_now > Il;                          % source in current limit
    Veq(clamp) = Il(clamp) ./ Gq(clamp);
    tau(clamp) = P.Cdec ./ Gq(clamp);
    % disconnected: only the loads discharge the node
    Veq(~c) = 0;
    tau(~c) = P.Cdec ./ Gq(~c);
    V = Veq + (V - Veq) .* exp(-dt ./ tau);

    Vm = V + P.noiseV * randn(N, 1);                % measured voltage
    Itest = testOn(k) * Vm / P.Rtest;               % measured test current
    Isrc = min(max((Vs - V) .* Gs, 0), Il) .* c;

    vok = Vm >= P.Vgood;
    hold = (hold + dt) .* vok;
    testPassed = testPassed & vok;                  % brown-out clears it
    if testOn(k)
        if k == 1 || ~testOn(k - 1), pulseOK(:) = true; end
        pulseOK = pulseOK & (Itest >= P.Igood);
        if t(k) - t(1) > 1e-3
            minV = min(minV, Vm);
        end
    elseif k > 1 && testOn(k - 1)
        testPassed = pulseOK & vok;                 % pulse just ended
    end
    pgNew = vok & hold >= P.Thold & testPassed;
    fell = pg & ~pgNew;
    lastPGoff(fell) = t(k);
    rose = pgNew & ~everPG;
    firstPG(rose) = t(k);
    everPG = everPG | pgNew;
    pg = pgNew;

    if keepTraces
        out.V(:, k) = Vm;  out.I(:, k) = Itest;  out.pg(:, k) = pg;
        out.Isrc(:, k) = Isrc;
    end
end
out.pass = everPG;
out.firstPG = firstPG;
out.lastPGoff = lastPGoff;
out.minV = minV;
out.minI = minV / P.Rtest;
out.finalV = V;
end
