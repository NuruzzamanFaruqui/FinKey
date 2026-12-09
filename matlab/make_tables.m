function make_tables(RES)
%MAKE_TABLES  Write Tables I-III (LaTeX, IEEEtran style) to tables/ and
%   print plain-text versions to the Command Window.
if ~exist('tables', 'dir'), mkdir tables; end
Y = '\checkmark';  N = '$\times$';  H = '$\sim$';

% ---------------- Table I: comparison ----------------
rows = {
 'FIDO2 security key',         Y, N, N, N, N, H;
 'EMV smart card',             Y, N, N, N, N, N;
 'Hardware security module',   N, N, H, N, N, N;
 'TOTP authenticator',         H, N, N, N, N, N;
 'Post-quantum cryptography',  N, N, N, N, H, N;
 '\textbf{FinKey (this work)}', Y, Y, Y, Y, Y, Y};
hdr = {'Approach', 'Physical presence', 'Processor-level', 'Both ends gated', ...
       'Info.-theoretic auth.', 'Survives total crypto break', 'Trusted display'};
fid = fopen(fullfile('tables', 'table1_comparison.tex'), 'w');
fprintf(fid, '\\begin{table}[t]\n\\centering\n\\caption{Comparison with existing approaches}\n\\label{tab:compare}\n');
fprintf(fid, '\\scriptsize\n\\setlength{\\tabcolsep}{2.5pt}\n\\begin{tabular}{lcccccc}\n\\hline\n');
fprintf(fid, '%s \\\\\n\\hline\n', strjoin(cellfun(@(s) ['\textbf{' s '}'], hdr, 'UniformOutput', false), ' & '));
for r = 1:size(rows, 1)
    fprintf(fid, '%s \\\\\n', strjoin(rows(r, :), ' & '));
end
fprintf(fid, '\\hline\n\\multicolumn{7}{l}{%s yes, %s partial, %s no.} \\\\\n', Y, H, N);
fprintf(fid, '\\end{tabular}\n\\end{table}\n');
fclose(fid);

% ---------------- Table II: security results ----------------
S = RES.E1.finkey;  B1 = RES.E1.B1;  B2 = RES.E1.B2;
names = {'A1 Replay', 'A2 Signal forger', 'A3 Learned predictor', 'A4 Host malware', ...
         'A5 Signal injector', 'A6 Omniscient AI'};
b1 = {B1.A1, B1.A2, [NaN NaN], B1.A4, [NaN NaN], B1.A6};
b2 = {B2.A1, B2.A2, B2.A3, B2.A4, [NaN NaN], B2.A6};
fid = fopen(fullfile('tables', 'table2_security.tex'), 'w');
fprintf(fid, '\\begin{table}[t]\n\\centering\n\\caption{Unauthorized commits per attacker level}\n\\label{tab:security}\n');
fprintf(fid, '\\scriptsize\n\\setlength{\\tabcolsep}{3pt}\n\\begin{tabular}{lrrrcc}\n\\hline\n');
fprintf(fid, '& \\multicolumn{3}{c}{\\textbf{FinKey}} & \\textbf{B1} & \\textbf{B2} \\\\\n');
fprintf(fid, '\\textbf{Attacker} & \\textbf{Attempts} & \\textbf{Succ.} & \\textbf{95\\%% UB} & \\textbf{rate} & \\textbf{rate} \\\\\n\\hline\n');
fprintf('\nTable II\n%-22s %12s %6s %10s %8s %8s\n', 'Attacker', 'Attempts', 'Succ', '95% UB', 'B1', 'B2');
for k = 1:6
    if k == 5, n = RES.E4.n_attack; s = RES.E4.pass_attack; else, n = S(k).n; s = S(k).s; end
    u = 1 - 0.05 ^ (1 / n);
    fprintf(fid, '%s & %s & %d & %s & %s & %s \\\\\n', names{k}, sci(n), s, sci(u), ...
        brate(b1{k}, k), brate(b2{k}, k));
    fprintf('%-22s %12d %6d %10.2e %8s %8s\n', names{k}, n, s, u, ...
        strrep(brate(b1{k}, k), '\%', '%'), strrep(brate(b2{k}, k), '\%', '%'));
end
fprintf(fid, '\\hline\n\\multicolumn{6}{l}{UB: Clopper--Pearson upper bound for zero successes.} \\\\\n');
fprintf(fid, '\\multicolumn{6}{l}{A5 on B1/B2: no physical check exists, so any approval signal passes.} \\\\\n');
fprintf(fid, '\\end{tabular}\n\\end{table}\n');
fclose(fid);

% ---------------- Table III: formal verification ----------------
V = RES.verify;
fid = fopen(fullfile('tables', 'table3_verification.tex'), 'w');
fprintf(fid, '\\begin{table}[t]\n\\centering\n\\caption{Exhaustive model checking of properties P1--P5}\n\\label{tab:verify}\n');
fprintf(fid, '\\scriptsize\n\\setlength{\\tabcolsep}{3pt}\n\\begin{tabular}{lrrccccc}\n\\hline\n');
fprintf(fid, '\\textbf{Design} & \\textbf{States} & \\textbf{Trans.} & \\textbf{P1} & \\textbf{P2} & \\textbf{P3} & \\textbf{P4} & \\textbf{P5} \\\\\n\\hline\n');
fprintf('\nTable III\n%-30s %8s %10s  P1 P2 P3 P4 P5\n', 'Design', 'States', 'Trans');
labels = containers.Map( ...
    {'none', 'no_counter', 'no_gate', 'no_confirm', 'no_tag_check', 'no_brownout', 'no_brownout+no_power_guard'}, ...
    {'\textbf{FinKey (as designed)}', 'Fault: no counter check', 'Fault: gate always powered', ...
     'Fault: no official confirm', 'Fault: no tag check', 'Fault: no brown-out reset', ...
     'Fault: no brown-out, no power guard'});
for k = 1:numel(V)
    cells = cell(1, 5);
    for p = 1:5
        if V(k).violations(p) == 0, cells{p} = 'holds'; else, cells{p} = '\textbf{fails}'; end
    end
    fprintf(fid, '%s & %d & %d & %s \\\\\n', labels(V(k).mutation), V(k).states, V(k).transitions, strjoin(cells, ' & '));
    fprintf('%-30s %8d %10d  %s\n', V(k).mutation, V(k).states, V(k).transitions, num2str(V(k).violations == 0));
    if k == 1, fprintf(fid, '\\hline\n'); end
end
fprintf(fid, '\\hline\n\\end{tabular}\n\\end{table}\n');
fclose(fid);
fprintf('\nWrote tables/table1_comparison.tex, table2_security.tex, table3_verification.tex\n');
end

function s = sci(x)
if x >= 1e4 || x < 1e-2
    e = floor(log10(x));  m = x / 10 ^ e;
    if abs(m - 1) < 1e-9, s = sprintf('$10^{%d}$', e);
    else, s = sprintf('$%.1f{\\times}10^{%d}$', m, e); end
else
    s = sprintf('%g', x);
end
end

function s = brate(v, k)
if k == 5, s = '100\%'; return; end
if isnan(v(1)), s = 'n/a'; return; end
r = v(2) / v(1);
if r == 0, s = '0'; else, s = sprintf('%.0f\\%%', 100 * r); end
end
