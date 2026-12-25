import json, numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
C = ['#257de0', '#f47230']; TXT, TXT2 = '#191919', '#666666'
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 8, 'axes.spines.top': False,
    'axes.spines.right': False, 'axes.edgecolor': TXT2, 'xtick.color': TXT2, 'ytick.color': TXT2,
    'savefig.bbox': 'tight'})
c = json.load(open('tb/pg_cosim.json'))
fig, axs = plt.subplots(4, 2, figsize=(7.2, 3.9), sharex=True,
                        gridspec_kw={'height_ratios': [2.2, 0.7, 0.7, 0.7], 'hspace': 0.25, 'wspace': 0.12})
titles = {'genuine': '(a) Genuine key (3.3 V, 0.5 A)', 'injected': '(b) Injected signal (3.3 V, 25 mA)'}
for j, name in enumerate(['genuine', 'injected']):
    rtl = np.array([list(map(int, l.split())) for l in open(f'tb/rtl_{name}.txt')])
    t = np.array([r['t'] for r in c[name]]) * 1e3; V = np.array([r['V'] for r in c[name]])
    vok = np.array([r['vok'] for r in c[name]])
    ax = axs[0, j]
    ax.plot(t, V, color=C[j], lw=1.2); ax.axhline(3.0, color=TXT, ls='--', lw=0.8)
    ax.text(23.8, 3.05, '$V_g$', ha='right', va='bottom', fontsize=7.5, color=TXT)
    ax.set_ylim(0, 3.7); ax.set_title(titles[name], fontsize=8.5, color=TXT, loc='left')
    ax.axvspan(1, 18, color='#f2f2f2', zorder=0)
    if j == 0: ax.set_ylabel('$V_{pin}$ (V)')
    for i, (sig, lab) in enumerate([(rtl[:, 0], 'test_en'), (vok, 'vok'), (rtl[:, 1], 'pg (RTL)')]):
        a = axs[i + 1, j]
        a.step(t, sig, where='post', color=TXT, lw=0.9); a.set_ylim(-0.2, 1.3); a.set_yticks([])
        if j == 0: a.set_ylabel(lab, rotation=0, ha='right', va='center', fontsize=7.5)
    axs[3, j].set_xlabel('Time (ms)')
axs[0, 0].text(1.2, 0.2, 'key inserted', fontsize=6.8, color=TXT2)
axs[0, 0].text(17.8, 0.2, 'removed', fontsize=6.8, color=TXT2, ha='right')
axs[3, 0].annotate('pg after 5.07 ms', (6.07, 1), xytext=(8.5, 0.55), fontsize=6.8, color=TXT2,
                   arrowprops=dict(arrowstyle='-', color=TXT2, lw=0.6))
axs[3, 1].text(12, 0.35, 'never asserted', fontsize=6.8, color=TXT2, ha='center')
fig.savefig('tb/fig10_pg_timing.pdf'); fig.savefig('tb/fig10_pg_timing.png', dpi=200)
