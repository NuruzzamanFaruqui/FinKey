function make_figures(resultsFile)
%MAKE_FIGURES  Build every paper figure and table from saved results.
if nargin < 1, resultsFile = fullfile('results', 'finkey_results_full.mat'); end
S = load(resultsFile, 'RES');  RES = S.RES;
close all;
fig1_hardware();
fig2_architecture();
fig3_waveforms(RES);
fig4_attacks(RES);
fig5_predictor(RES);
fig6_failsafe(RES);
figS_supplement(RES);
make_tables(RES);
end
