function P = finkey_params()
%FINKEY_PARAMS  All FinKey simulation parameters and their default values.
%   Every value here is a design default and can be swept by the experiments.

% ---------------- Cryptographic core ----------------
P.L          = 8;        % message blocks per transaction
P.poolSize   = 20000;    % one-time codes per FinKey pool
P.window     = 5;        % bank counter look-ahead window
P.nPins      = 8;        % Fin Pins (4 rail pins + 4 button pins)
P.nButtons   = 4;        % physical buttons on a FinKey
P.nPress     = 6;        % presses per transaction (random pattern)

% ---------------- Physical layer (per Fin Pin) ----------------
P.Vrail      = 3.3;      % FinKey regulated rail (V)
P.Rsrc       = 0.5;      % FinKey source resistance (ohm)
P.IlimKey    = 0.5;      % FinKey current limit (A)
P.Cdec       = 10e-6;    % Fin Domain decoupling capacitance (F)
P.Rpd        = 10e3;     % pull-down resistor to ground (ohm)
P.Rtest      = 33;       % switched test load (ohm) -> 100 mA at 3.3 V
P.Rdomain    = 66;       % Fin Domain load once powered (ohm) -> 50 mA
P.Vgood      = 3.0;      % power-good voltage threshold (V)
P.Igood      = 0.050;    % power-good minimum test-load current (A)
P.Thold      = 5e-3;     % power-good hold time (s)
P.testPeriod = 2e-3;     % test-load pulse period (s)
P.testOn     = 0.5e-3;   % test-load pulse width (s)
P.dt         = 5e-6;     % physical simulation step (s)
P.noiseV     = 0.005;    % measurement noise, 1 sigma (V)

% ---------------- Signal-injection attacker (A5) ----------------
P.injV       = [2.5 5.0];    % injected logic level range (V)
P.injR       = [10 10e3];    % driver output resistance range (ohm)
P.injIlim    = [0.002 0.040];% driver current limit range (A), GPIO class

% ---------------- Network and bank ----------------
P.latency    = [0.020 0.200];% one-way latency range (s)
P.loss       = 0.001;        % packet loss probability
P.highValue  = 10000;        % official confirm threshold (dollars)
P.gateService= 2e-3;         % Bank Gate verification time (s)
P.gateServers= 8;            % parallel verification units
P.officials  = 5;            % officials on shift (tiered mode)
P.confirmMean= 20;           % mean official confirm time (s)
P.amountMu   = log(120);     % payment amount, lognormal median $120
P.amountSig  = 1.6;

% ---------------- Experiments ----------------
P.E1attempts = 1e7;      % attempts per digital attacker level
P.E3seqLen   = 16;       % predictor input length (codes)
P.E4trials   = 1e6;      % signal-injection trials
P.E5trials   = 1e4;      % key-removal trials
P.E8txns     = 1e6;      % transactions per sync setting
P.seed       = 2026;     % seed for honest-traffic and attacker RNG only
end
