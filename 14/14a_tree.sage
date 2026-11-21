r"""
The desubstitution tree of 14a: starting from 14a, desubstitute every set in
both directions (e1: merge columns, e2: merge rows) and repeat on the new sets,
breadth first.  A branch stops when

  * the direction has no markers (radius 1, 2 or 3, and the markers must
    occur in every tiling: T minus the markers does not tile some s x s square),
  * or the new set is equivalent to a set already in the tree (colour
    renaming, or colour renaming after a rotation/reflection): a loop if that
    set is an ancestor, a merge of two branches otherwise,
  * or the tree has MAXNODES sets.

For each direction both sides are computed and the one with fewer tiles is
kept (side "right" on a tie), so every set has at most two children.

Run:  sage 14a_tree.sage
"""
from slabbe import WangTileSet

MAXNODES = 15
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

def desubstitute(T, i, r, M):
    """Both sides; keep the one with fewer tiles."""
    res = [(side,) + tuple(T.find_substitution(M, i=i, radius=r, side=side, solver="dancing_links")[:1])
           for side in ("right", "left")]
    return min(res, key=lambda x: len(x[1]))

nodes = [dict(T=WangTileSet([tuple(t) for t in TILES]), parent=None, step='14a')]
edges = []                     # (from, to, label, kind)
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
        side, T1 = desubstitute(T, i, r, M)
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
