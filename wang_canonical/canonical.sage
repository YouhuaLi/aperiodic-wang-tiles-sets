# Canonical form of a Wang tile set up to
#   (1) bijection of tiles, (2) bijection of edge colours, (3) the dihedral group D4.
# Tiles are 4-tuples (E, N, W, S) = (right, top, left, bottom), Labbe's convention.
#
# Horizontal colours (E/W) and vertical colours (N/S) never meet, so they are two
# separate alphabets; a 90-degree rotation swaps them.  The tile set is encoded as a
# vertex-coloured graph and canonised with bliss/nauty through Sage; the minimum over
# the 8 symmetries is a complete invariant:
#   canonical_form(T1) == canonical_form(T2)  <=>  T1 and T2 are equivalent.

def _rot(t):   # rotate 90 degrees counterclockwise: the bottom edge becomes the right edge
    E, N, W, S = t
    return (S, E, N, W)

def _refl(t):  # mirror in a vertical axis
    E, N, W, S = t
    return (W, N, E, S)

def dihedral_images(tiles):
    out, cur = [], list(tiles)
    for _ in range(4):
        out.append(cur)
        out.append([_refl(t) for t in cur])
        cur = [_rot(t) for t in cur]
    return out

def _canon_fixed_orientation(tiles):
    tiles = sorted(set(tuple(t) for t in tiles))
    H = sorted(set([t[0] for t in tiles] + [t[2] for t in tiles]), key=str)
    V = sorted(set([t[1] for t in tiles] + [t[3] for t in tiles]), key=str)
    G = Graph()
    for i, (E, N, W, S) in enumerate(tiles):
        for side, col, kind in (('E', E, 'h'), ('N', N, 'v'), ('W', W, 'h'), ('S', S, 'v')):
            G.add_edge(('t', i), (side, i))
            G.add_edge((side, i), (kind, col))
    cells = [[('t', i) for i in range(len(tiles))]]
    cells += [[(s, i) for i in range(len(tiles))] for s in 'ENWS']
    cells += [[('h', c) for c in H], [('v', c) for c in V]]
    _, cert = G.canonical_label(partition=cells, certificate=True)
    rankH = {c: r for r, c in enumerate(sorted(H, key=lambda c: cert[('h', c)]))}
    rankV = {c: r for r, c in enumerate(sorted(V, key=lambda c: cert[('v', c)]))}
    return tuple(sorted((rankH[E], rankV[N], rankH[W], rankV[S]) for (E, N, W, S) in tiles))

def canonical_form(tiles):
    return min(_canon_fixed_orientation(img) for img in dihedral_images(tiles))

def equivalent(T1, T2):
    return canonical_form(T1) == canonical_form(T2)

if __name__ == '__main__' and not globals().get('_NO_SELFTEST'):
    import random
    random.seed(int(1))
    JR = [(2,4,2,1), (2,2,2,0), (1,1,3,1), (1,2,3,2), (3,1,3,3), (0,1,3,1),
          (0,0,0,1), (3,1,0,2), (0,2,1,2), (1,2,1,4), (3,3,1,2)]
    cf = canonical_form(JR)
    print("JR canonical form:", cf)
    ok = True
    for trial in range(50):
        img = random.choice(dihedral_images(JR))
        h = list(range(10)); random.shuffle(h)   # random relabelling of colours
        v = list(range(10, 20)); random.shuffle(v)
        T = [(h[E], v[N], h[W], v[S]) for (E, N, W, S) in img]
        random.shuffle(T)
        ok &= canonical_form(T) == cf
    print("50 random rotated/reflected/relabelled/shuffled copies agree:", ok)
    JRp = list(JR); JRp[0] = (2,4,2,0)       # change a single edge
    print("one edge changed -> different form:", canonical_form(JRp) != cf)
