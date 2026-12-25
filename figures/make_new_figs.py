"""New figures for the Elsevier version, drawn only from real run outputs:
 figS1 transistor-level Monte Carlo (spice/mc_samples_1000_10000.json)
 figS2 Proposition 1 design rule with MATLAB sensitivity points (E9 runs)
 figS3 desynchronization vs packet loss (MATLAB run_E8 output, E9 run)"""
import json, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
C = ['#257de0', '#f47230', '#00b894', '#f2a600', '#ee7fac']
TXT, TXT2 = '#191919', '#666666'
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 8.5, 'axes.edgecolor': TXT2,
    'axes.labelcolor': TXT, 'xtick.color': TXT2, 'ytick.color': TXT2, 'axes.spines.top': False,
    'axes.spines.right': False, 'axes.grid': True, 'grid.color': '#e6e6e6', 'grid.linewidth': 0.6,
    'legend.frameon': False, 'savefig.bbox': 'tight'})

# ---------- figS1: SPICE Monte Carlo ----------
d = json.load(open('../spice/mc_samples_1000_10000.json'))
fig, axs = plt.subplots(1, 3, figsize=(7.2, 2.3), sharey=True)
bins = np.linspace(0, 3.5, 71)
for ax, T in zip(axs, ['-40', '25', '85']):
    r = d[T]
    ax.hist(r['inj_v'], bins=bins, color=C[1], edgecolor='white', linewidth=0.4,
            weights=np.ones(len(r['inj_v'])) / len(r['inj_v']), label='Injected signals ($n=10^4$)')
    ax.hist(r['gen_v'], bins=bins, color=C[0], edgecolor='white', linewidth=0.4,
            weights=np.ones(len(r['gen_v'])) / len(r['gen_v']), label='Genuine keys ($n=10^3$)')
    ax.axvline(3.0, color=TXT, lw=1, ls='--')
    ax.text(2.95, 0.83, '$V_g$', ha='right', color=TXT, fontsize=8)
    ax.set_title(f"{T.replace('-', '−')} °C", color=TXT, fontsize=9)
    ax.set_xlim(0, 3.5); ax.set_ylim(0, 0.9)
    ax.text(0.03, 0.97, f"max injected {max(r['inj_v']):.2f} V\nmin genuine {min(r['gen_v']):.3f} V",
            transform=ax.transAxes, va='top', fontsize=7, color=TXT2)
axs[0].set_ylabel('Fraction of runs')
fig.supxlabel('Minimum pin voltage under test load (V)', fontsize=8.5, color=TXT, y=-0.04)
h, l = axs[0].get_legend_handles_labels()
fig.legend(h[::-1], l[::-1], loc='upper center', ncol=2, bbox_to_anchor=(0.5, 1.08))
fig.savefig('figS1_spice_mc.pdf'); fig.savefig('figS1_spice_mc.png', dpi=200)

# ---------- figS2: Proposition 1 design rule ----------
Vmax, Vg, RT, Ilim = 5.0, 3.0, 33.0, 0.040
GT = 1 / RT
Cd = np.linspace(2e-6, 26e-6, 200)
Ton_star = Cd * (Vmax - Vg) / (Vg * GT - Ilim) * 1e3
fig, ax = plt.subplots(figsize=(3.5, 2.6))
ax.fill_between(Cd * 1e6, 0, Ton_star, color=C[1], alpha=0.12, linewidth=0)
ax.plot(Cd * 1e6, Ton_star, color=TXT, lw=1.5)
ax.text(25.5, 0.06, 'stored charge can\nsustain the pin', color=TXT2, fontsize=7, ha='right', va='bottom')
pts = [(4.7, 0.5, 0), (10, 0.5, 0), (10, 0.4, 0), (10, 1.0, 0), (22, 0.5, 44), (22, 1.0, 0)]
for c, t, n in pts:
    ok = n == 0
    ax.plot(c, t, 'o' if ok else 'X', ms=8 if ok else 9, color=C[0] if ok else C[1],
            markeredgecolor='white', markeredgewidth=1.2, zorder=3)
ax.annotate('44 / $10^5$ injected passed', (22, 0.5), xytext=(9.0, 0.22), fontsize=7, color=TXT,
            arrowprops=dict(arrowstyle='-', color=TXT2, lw=0.6))
ax.annotate('0 / $10^5$', (22, 1.0), xytext=(17.0, 1.15), fontsize=7, color=TXT,
            arrowprops=dict(arrowstyle='-', color=TXT2, lw=0.6))
ax.set_xlabel('Decoupling capacitance $C_d$ ($\\mu$F)')
ax.set_ylabel('Test-pulse width $T_{on}$ (ms)')
ax.set_xlim(2, 26); ax.set_ylim(0, 1.3)
from matplotlib.lines import Line2D
ax.legend(handles=[Line2D([], [], color=TXT, lw=1.5, label='$T_{on}^{*}$ bound'),
                   Line2D([], [], marker='o', ls='', color=C[0], ms=7, label='simulated, 0 passed'),
                   Line2D([], [], marker='X', ls='', color=C[1], ms=8, label='simulated, attacks passed')],
          loc='lower left', bbox_to_anchor=(0, 1.0), fontsize=7, ncol=1)
fig.savefig('figS2_design_rule.pdf'); fig.savefig('figS2_design_rule.png', dpi=200)

# ---------- figS3: desynchronization ----------
loss = np.array([0.1, 1, 2, 5, 10])
D = {1: [1009, 9711, 19569, 47278, 89518], 2: [2, 101, 374, 2375, 8969],
     3: [0, 0, 6, 127, 890], 5: [0, 0, 0, 0, 4], 8: [0, 0, 0, 0, 0]}
fig, ax = plt.subplots(figsize=(3.5, 2.6))
for k, (W, v) in enumerate(D.items()):
    v = np.array(v, float); nz = v > 0
    if not nz.any(): continue
    ax.plot(loss[nz], v[nz], '-o', color=C[k], lw=2, ms=5, markeredgecolor='white', label=f'$W={W}$')
ax.set_xscale('log'); ax.set_yscale('log')
ax.set_ylim(0.5, 2e5)
ax.set_yticks([1, 10, 100, 1e3, 1e4, 1e5]); ax.set_yticklabels(['1', '10', '$10^2$', '$10^3$', '$10^4$', '$10^5$'])
ax.set_xticks(loss); ax.set_xticklabels(['0.1', '1', '2', '5', '10'])
ax.set_xlabel('Packet loss (%)'); ax.set_ylabel('Desynchronizations per $10^6$')
ax.legend(loc='upper left', fontsize=7, ncol=2)
ax.text(0.98, 0.04, 'no event: $W=8$ at all losses,\n$W=5$ up to 5%, $W=3$ up to 1%', transform=ax.transAxes, ha='right', va='bottom', fontsize=6.5, color=TXT2)
fig.savefig('figS3_desync.pdf'); fig.savefig('figS3_desync.png', dpi=200)
print('ok')
