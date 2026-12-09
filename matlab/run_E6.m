function R = run_E6(P)
%RUN_E6  Throughput and latency at the bank: tiered approval vs session
%   powering. Discrete-event simulation of the Bank Gate verification units
%   and (tiered mode) the officials who confirm high-value payments.
rng(P.seed + 6);
rates = round(logspace(1, 4, 13));            % payments per minute
dur = 600;                                    % simulated seconds per point
R.rates = rates;
for modeS = ["tiered", "session"]
    mode = char(modeS);
    thr = zeros(size(rates));  lat = thr;  latHigh = thr;  p99 = thr;
    for k = 1:numel(rates)
        lam = rates(k) / 60;
        n = poissrnd(lam * dur);
        arr = sort(rand(n, 1) * dur);
        amt = exp(P.amountMu + P.amountSig * randn(n, 1));
        high = amt >= P.highValue;
        % stage 1: Bank Gate verification, c parallel units (FCFS)
        free = zeros(P.gateServers, 1);
        done1 = zeros(n, 1);
        for i = 1:n
            [f, j] = min(free);
            st = max(arr(i), f);
            free(j) = st + P.gateService * (0.5 + rand);
            done1(i) = free(j);
        end
        done = done1;
        if strcmp(mode, 'tiered')
            % stage 2: official confirmation for high-value payments
            off = zeros(P.officials, 1);
            hi = find(high);
            [~, o] = sort(done1(hi));  hi = hi(o);
            for i = hi'
                [f, j] = min(off);
                st = max(done1(i), f);
                off(j) = st + exprnd(P.confirmMean);
                done(i) = off(j);
            end
        end
        fin = done <= dur;
        thr(k) = sum(fin) / dur * 3600;
        L = done - arr;
        lat(k) = mean(L(~high));
        latHigh(k) = mean(L(high));
        p99(k) = prctile(L, 99);
    end
    R.(mode).throughput_per_hour = thr;
    R.(mode).mean_latency_s = lat;
    R.(mode).mean_latency_high_s = latHigh;
    R.(mode).p99_latency_s = p99;
end
R.high_fraction = mean(exp(P.amountMu + P.amountSig * randn(1e6, 1)) >= P.highValue);
fprintf('E6: high-value share %.3f%%, max tiered throughput %.0f/h\n', ...
    100 * R.high_fraction, max(R.tiered.throughput_per_hour));
end
