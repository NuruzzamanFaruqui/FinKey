function RES = run_all(mode)
%RUN_ALL  Run every FinKey experiment and save the results.
%   run_all          full experiment sizes (as in finkey_params)
%   run_all('quick') reduced sizes, to check everything runs end to end
if nargin < 1, mode = 'full'; end
here = fileparts(mfilename('fullpath'));
cd(here);
if ~exist('results', 'dir'), mkdir results; end
P = finkey_params();
if strcmp(mode, 'quick')
    P.E1attempts = 1e6;  P.E4trials = 1e5;  P.E5trials = 1e3;  P.E8txns = 1e5;
end
RES.P = P;  RES.mode = mode;  RES.started = datetime('now');
fprintf('\n===== FinKey simulation (%s) =====\n', mode);
fprintf('MATLAB %s\n', version);
RES.tests = test_crypto();
RES.E1 = run_E1(P);   fprintf('E1 done (%.0f s)\n', RES.E1.seconds);
RES.E4 = run_E4(P);
RES.E5 = run_E5(P);
RES.E6 = run_E6(P);
RES.E8 = run_E8(P);
RES.verify = run_verify();
RES.E3 = run_E3(P);
RES.finished = datetime('now');
save(fullfile('results', ['finkey_results_' mode '.mat']), 'RES', '-v7.3');
print_summary(RES);
end

function print_summary(RES)
S = RES.E1.finkey;
fprintf('\n----- Table II: unauthorized commits -----\n');
fprintf('%-22s %12s %8s %12s\n', 'Attacker', 'Attempts', 'Success', '95% UB');
for k = 1:numel(S)
    n = S(k).n;  s = S(k).s;
    if k == 5, n = RES.E4.n_attack; s = RES.E4.pass_attack; end
    fprintf('%-22s %12d %8d %12.2e\n', S(k).name, n, s, 1 - 0.05^(1 / n));
end
fprintf('A3 bit accuracy vs FinKey: %.4f\n', RES.E1.A3_bit_accuracy_finkey);
fprintf('B1: A1 %d/%d, A2 %d/%d, A4 %d/%d, A6 %d/%d\n', RES.E1.B1.A1(2), RES.E1.B1.A1(1), ...
    RES.E1.B1.A2(2), RES.E1.B1.A2(1), RES.E1.B1.A4(2), RES.E1.B1.A4(1), RES.E1.B1.A6(2), RES.E1.B1.A6(1));
fprintf('B2: A1 %d/%d, A2 %d/%d, A3 %d/%d, A4 %d/%d, A6 %d/%d\n', RES.E1.B2.A1(2), RES.E1.B2.A1(1), ...
    RES.E1.B2.A2(2), RES.E1.B2.A2(1), RES.E1.B2.A3(2), RES.E1.B2.A3(1), RES.E1.B2.A4(2), RES.E1.B2.A4(1), ...
    RES.E1.B2.A6(2), RES.E1.B2.A6(1));
fprintf('E4 genuine pass %d/%d, first PG ms [%s]\n', RES.E4.pass_genuine, RES.E4.n_genuine, num2str(RES.E4.firstPG_ms, 3));
fprintf('E5 halt us [min med p99 max] = [%s], tags after removal %d/%d\n', ...
    num2str(RES.E5.halt_stats_us, 3), RES.E5.tags_after_removal, RES.E5.protocol_trials);
fprintf('Crypto tests all pass: %d\n', RES.tests.all_pass);
fprintf('Elapsed: %s\n', char(RES.finished - RES.started));
end
