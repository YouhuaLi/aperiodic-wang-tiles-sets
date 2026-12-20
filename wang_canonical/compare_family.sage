# Canonical forms of U19, Z16, 14a, 14b, 13a/b/c and the 15-tile certificate chain (stripes/chain15.pkl).
# Repo tiles are (W, N, S, E); canonical.sage wants (E, N, W, S).
import sys, pickle
sys.path.insert(0, '../kari2')
_NO_SELFTEST = True
load('canonical.sage')
from labbe_u19 import U19, Z16
P = '../stripes/'
def wnse(T): return [(t[3], t[1], t[0], t[2]) for t in T]
sets = [('U19', U19), ('Z16', Z16),
        ('14a', pickle.load(open(P + 'c14a.pkl', 'rb'))), ('14b', pickle.load(open(P + 'c14b.pkl', 'rb'))),
        ]
for f in ('mp14a', 'mp14b'):
    sets += [('%s[%d]' % (f, i), X) for i, (_, X, *rest) in enumerate(pickle.load(open(P + f + '.pkl', 'rb')))]
sets += [(nm.replace('mp14a<0', '13a').replace('mp14a<1', '13b').replace('mp14b<0', '13c'), X)
         for nm, X, _ in pickle.load(open(P + 'lift13.pkl', 'rb'))]
sets += [('chain15[%d]' % k, T) for k, T in enumerate(pickle.load(open(P + 'chain15.pkl', 'rb'))[0])]
cf = {nm: canonical_form(wnse(T)) for nm, T in sets}
classes = {}
for nm, _ in sets: classes.setdefault(cf[nm], []).append(nm)
for k, (form, names) in enumerate(sorted(classes.items(), key=lambda kv: (len(kv[0]), kv[1]))):
    H = len({c for t in form for c in (t[0], t[2])}); V = len({c for t in form for c in (t[1], t[3])})
    print('class %d: %2d tiles, %d+%d colours: %s' % (k, len(form), H, V, ', '.join(names)))
for nm in ['U19', 'Z16', '14a', '14b', '13a', '13b', '13c']:
    print(nm, cf[nm])
