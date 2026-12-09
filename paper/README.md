# Paper source

LaTeX source of the brief, for the `IEEEtran` journal class (IEEE Transactions on Circuits and Systems II: Express Briefs, 5 pages).

To compile:

1. In MATLAB, run `make_figures` from the `matlab/` folder.
2. Create `paper/figures/` and copy these six PDFs into it from `matlab/figures/`:
   `fig1_hardware.pdf`, `fig2_architecture.pdf`, `fig3_waveforms.pdf`,
   `fig4_attacks.pdf`, `fig5_predictor.pdf`, `fig6_failsafe.pdf`.
3. Run `pdflatex main`, `bibtex main`, then `pdflatex main` twice (or upload the folder to Overleaf).
