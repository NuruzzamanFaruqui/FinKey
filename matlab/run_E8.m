function R = run_E8(P)
%RUN_E8  Does the FinKey and bank counter stay in sync under packet loss?
%   A lost packet burns its code on the user side. The bank accepts any
%   unused code within the look-ahead window. Desync happens when more
%   consecutive codes are lost than the window covers.
rng(P.seed + 8);
losses = [0 0.001 0.01 0.02 0.05 0.10];
windows = [1 2 3 5 8 12 20];
n = P.E8txns;
R.losses = losses;  R.windows = windows;
R.desync_per_million = zeros(numel(windows), numel(losses));
R.codes_wasted_pct = zeros(numel(windows), numel(losses));
for i = 1:numel(windows)
    W = windows(i);
    for j = 1:numel(losses)
        lost = rand(n, 1) < losses(j);
        % run lengths of consecutive losses
        d = diff([0; lost; 0]);
        runs = find(d == -1) - find(d == 1);
        R.desync_per_million(i, j) = sum(runs >= W) / n * 1e6;
        R.codes_wasted_pct(i, j) = 100 * mean(lost);
    end
end
R.analytic_default = P.loss ^ P.window;      % P(desync) per transaction, default
fprintf('E8: desync per million at default (W=%d, loss=%.1f%%): %.3g\n', ...
    P.window, 100 * P.loss, R.desync_per_million(windows == P.window, losses == P.loss));
end
