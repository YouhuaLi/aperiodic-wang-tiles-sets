r"""
The desubstitution closure of 14a: starting from 14a, desubstitute every set
in both directions (e1: merge columns, e2: merge rows) and on both sides, and
repeat on the new sets, breadth first.  A branch stops when

  * the direction has no markers (radius 1, 2 or 3, and the markers must
    occur in every tiling: T minus the markers does not tile some s x s square),
  * or the new set is equivalent to a set already in the tree (colour
    renaming, or colour renaming after a rotation/reflection): a loop if that
    set is an ancestor, a merge of two branches otherwise,
  * or the closure has MAXNODES sets (a safety limit; not reached).

After each desubstitution the tiles that admit no surrounding of radius 2
are removed (they appear in no tiling).  Every set has at most four children
(two directions, two sides).  The result
is also written to 14a_closure.json.

Run:  sage 14a_closure.sage
"""
from slabbe import WangTileSet

MAXNODES = 200
TILES = ["CKAN", "ALAK", "BLAN", "CNBN", "CNCM", "APBP", "COCQ", "APCO", "BPCQ",
         "DMDK", "EMDN", "DNDL", "DODP", "DQEP"]

def markers(T, i):
    """(radius, M, s) for the first radius with markers in the direction e_i, or None."""
    for r in (1, 2, 3):
        for M in T.find_markers(i=i, radius=r, solver="dancing_links"):
            rest = WangTileSet([t for k, t in enumerate(T) if k not in M])
            s = next((s for s in range(1, 13) if not rest.solver(s, s).has_solution(solver="dancing_links")), None)
            if s is not None:
                return r, M, s
    return None

def prune(T):
    """Remove the tiles that admit no surrounding of radius 2, until nothing changes.
    They appear in no tiling, so the tilings are the same."""
    while True:
        T1 = T.tiles_allowing_surrounding(2, solver="dancing_links")
        if len(T1) == len(T):
            return T
        T = T1

def desubstitute(T, i, r, M, side):
    return prune(T.find_substitution(M, i=i, radius=r, side=side, solver="dancing_links")[0])

nodes = [dict(T=WangTileSet([tuple(t) for t in TILES]), parent=None, step='14a')]
edges = []                     # (from, to, label, kind)
iso_sets = {}                  # (from, label) -> new set, for the edges that close up to isometry
queue = [0]
while queue:
    n = queue.pop(0)
    T = nodes[n]['T']
    for i in (1, 2):
        mk = markers(T, i)
        if mk is None:
            edges.append((n, None, 'e%s' % i, 'no markers'))
            continue
        r, M, s = mk
        for side in ("right", "left"):
            T1 = desubstitute(T, i, r, M, side)
            label = 'e%s r%s |M|=%s %s' % (i, r, len(M), side)
            hit = next((k for k, N in enumerate(nodes) if len(N['T']) == len(T1) and N['T'].is_equivalent(T1)), None)
            iso = False
            if hit is None:
                hit = next((k for k, N in enumerate(nodes) if len(N['T']) == len(T1) and N['T'].is_equivalent_up_to_isometry(T1)), None)
                iso = hit is not None
            if hit is not None:
                anc, a = set(), n
                while a is not None:
                    anc.add(a); a = nodes[a]['parent']
                kind = ('loop' if hit in anc else 'merge') + (' (up to isometry)' if iso else '')
                edges.append((n, hit, label, kind))
                if iso:
                    iso_sets[n, label] = T1
            elif len(nodes) < MAXNODES:
                nodes.append(dict(T=T1, parent=n, step=label))
                edges.append((n, len(nodes) - 1, label, 'new'))
                queue.append(len(nodes) - 1)
            else:
                edges.append((n, None, label, 'not expanded (%s tiles, node limit)' % len(T1)))

def show(n, indent=''):
    print('%s[%s] %s tiles' % (indent, n, len(nodes[n]['T'])))
    for a, b, label, kind in edges:
        if a != n:
            continue
        if kind == 'new':
            print('%s  %s ->' % (indent, label))
            show(b, indent + '    ')
        elif b is None:
            print('%s  %s: %s' % (indent, label, kind))
        else:
            print('%s  %s -> [%s] %s tiles: %s' % (indent, label, b, len(nodes[b]['T']), kind))

show(0)
print()
print('%s sets; loops: %s; merges: %s; dead ends (no markers): %s' % (len(nodes),
      sum(k.startswith('loop') for *_, k in edges), sum(k.startswith('merge') for *_, k in edges),
      sum(k == 'no markers' for *_, k in edges)))

# Identify known sets, name the symmetries of the edges closing up to
# isometry, and write everything to 14a_closure.json
import json, os, pickle, sys
STUDY = '/Users/y.li/code/math/aperiodic_wang_tiles_study/kari_exploration/'
sys.path.insert(0, STUDY + 'kari2')
from labbe_u19 import U19, Z16
num = lambda raw: WangTileSet([('ABCDEFG'[e], 'KLMNOPQ'[n], 'ABCDEFG'[w], 'KLMNOPQ'[s]) for (w, n, s, e) in raw])
KNOWN = {'14b': num(pickle.load(open(STUDY + 'stripes/c14b.pkl', 'rb'))),
         '15': num(pickle.load(open(STUDY + 'stripes/chain15.pkl', 'rb'))[0][0]),
         'Z16': WangTileSet([(e, n, w, s) for (w, n, s, e) in Z16]),
         'U19': WangTileSet([(e, n, w, s) for (w, n, s, e) in U19])}

def rot90(t):
    """The tile (E, N, W, S) rotated by 90° counterclockwise."""
    return (t[3], t[0], t[1], t[2])

def sym(name, t):
    t = tuple(t)
    if name.endswith('m'):
        t = (t[2], t[1], t[0], t[3])          # left-right mirror
    for _ in range(int(name[3:].rstrip('m')) // 90):
        t = rot90(t)
    return t

SYMS = ['rot%s%s' % (a, m) for m in ('', 'm') for a in (0, 90, 180, 270)]

def syms(A, B):
    """The symmetries g with A equivalent to g(B)."""
    return [g for g in SYMS if A.is_equivalent(WangTileSet([sym(g, t) for t in B]))]

out = dict(nodes=[], edges=[])
for n, N in enumerate(nodes):
    ids = [dict(name=k, sym=syms(N['T'], K)[0]) for k, K in KNOWN.items()
           if len(K) == len(N['T']) and syms(N['T'], K)]
    out['nodes'].append(dict(id=n, size=len(N['T']), parent=N['parent'], known=ids,
                             tiles=[''.join(t) if all(len(c) == 1 for c in t) else '|'.join(t) for t in N['T']]))
for a, b, label, kind in edges:
    e = dict(source=a, target=b, label=label, kind=kind)
    if (a, label) in iso_sets:
        e['sym'] = syms(iso_sets[a, label], nodes[b]['T'])
    out['edges'].append(e)
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath('14a_closure.sage')), '14a_closure.json'), 'w'), indent=1, default=int)
print('known sets:', [(d['id'], d['known']) for d in out['nodes'] if d['known']])
print('wrote 14a_closure.json')
