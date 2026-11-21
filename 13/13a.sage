r"""
13a is aperiodic: three steps of marker desubstitution (merge columns, rows,
columns) lead to a set T3 equivalent to 14b, and 14b is self-similar (four more
desubstitutions lead back to 14b, see 14/14b.sage).

13a itself is not self-similar under marker desubstitution: in the
aperiodic_wang_tiles_study repository the whole desubstitution tree of 13a was
computed (radius <= 5, kari_exploration/stripes/self13.py) and 13a lies on no
loop.  So the certificate is a chain followed by a loop:

    13a <-Chi- 14b <-Phi- 14b

where Chi is the composite of the three desubstitutions and the bijection
14b -> T3, and Phi is the self-similarity of 14b.  Every desubstitution is
recognizable and onto (every tiling contains markers, checked below), so a
periodic tiling of 13a would give a periodic tiling of 14b, and 14b is
aperiodic because Phi is expansive in both directions.  The tilings of 13a are
the shifts of the images Chi(t) of the tilings t of 14b.

Tiles: lift13.pkl (entry mp14a<0) of the aperiodic_wang_tiles_study repository
(kari_exploration/stripes), with the same colour conversion as 14a and 14b.

Cartesian-like coordinates as in Exercise 3.3: w[i][j] is the letter in column
i (left to right) and row j (bottom to top).

Run:  sage 13a.sage
"""
from slabbe import Substitution2d, WangTileSet

# The Wang tiles written as in the paper: each tile is the string of its
# colours (right, top, left, bottom), i.e. slabbe's convention (E, N, W, S).
# Colours on vertical edges (left/right) are A-E, on horizontal edges
# (top/bottom) K-Q; a numeric (W, N, S, E) tile (w, n, s, e) becomes
# 'ABCDE'[e] + 'KLMNOPQ'[n] + 'ABCDE'[w] + 'KLMNOPQ'[s].
TILES = ["DOAL", "DKBK", "CLBM", "BLBO", "COBN", "DOBO", "BKCK", "CMCN", "BNCN",
         "AKDK", "DMDO", "BNDM", "CNDO"]
TILES14b = ["AKBL", "BKBM", "BKCK", "CNDK", "DNDO", "BODK", "CPAQ", "DPBQ", "DPCP",
            "BQAQ", "EKEN", "ELEK", "EMEO", "EQEP"]
A14b = range(14)

# The chain: Chi maps every tile of 14b to a patch of 13a
Chi = Substitution2d({0: [[8,7],[1,6],[11,4]], 1: [[8,7],[1,6],[12,4]], 2: [[11,7],[1,6],[12,4]],
    3: [[11,4],[1,6],[10,2]], 4: [[12,4],[6,6],[5,3]], 5: [[11,4],[1,6],[12,4]],
    6: [[1,6],[10,2]], 7: [[6,6],[5,3]], 8: [[9,6],[0,3]], 9: [[1,6],[12,4]],
    10: [[10],[9],[0]], 11: [[11],[1],[10]], 12: [[12],[6],[5]], 13: [[9],[0]]})

# The loop: the self-similarity Phi of 14b (as in 14/14b.sage)
Phi = Substitution2d({0: [[5,12,1],[0,11,0],[6,13,9]], 1: [[5,12,1],[1,11,0],[7,13,9]],
    2: [[3,10,2],[2,11,0],[7,13,9]], 3: [[3,10,5],[2,11,0],[7,13,6]],
    4: [[4,10,5],[5,12,1],[7,13,7]], 5: [[3,10,5],[2,11,0],[7,13,9]],
    6: [[2,11,0],[7,13,6]], 7: [[5,12,1],[7,13,7]], 8: [[3,10,2],[8,13,7]],
    9: [[2,11,0],[7,13,9]], 10: [[4,10],[3,10],[8,13]], 11: [[3,10],[2,11],[7,13]],
    12: [[4,10],[5,12],[7,13]], 13: [[3,10],[8,13]]})

def dominoes(w):
    """Horizontal and vertical dominoes of the 2-dimensional word w."""
    h = {(w[i][j], w[i+1][j]) for i in range(len(w) - 1) for j in range(len(w[0]))}
    v = {(w[i][j], w[i][j+1]) for i in range(len(w)) for j in range(len(w[0]) - 1)}
    return h, v

def valid(w, tiles):
    """w is a valid patch of the Wang tiles (E = W across vertical edges, N = S across horizontal ones)."""
    h, v = dominoes(w)
    return all(tiles[a][0] == tiles[b][2] for a, b in h) and all(tiles[a][1] == tiles[b][3] for a, b in v)

# Phi is expansive in both directions (blocks of 2 or 3 columns and 2 or 3
# rows), and Chi(Phi^n(a)) is a valid patch of 13a for every tile a of 14b: 13a
# admits arbitrarily large valid patches, so its tilings space is not empty.
assert all(len(Phi([[a]])) in (2, 3) and len(Phi([[a]])[0]) in (2, 3) for a in A14b)
for a in A14b:
    w = [[a]]
    for n in range(3):
        w = Phi(w)
        assert valid(w, TILES14b) and valid(Chi(w), TILES)
print('Phi^n(a) and Chi(Phi^n(a)) are valid patches for every tile a of 14b and n <= 3')

def desubstitute(T, i, radius, side):
    """FindMarkers then FindSubstitution in the direction e_i.  We also check
    that T minus the markers cannot tile some s x s square, so that every
    tiling of T contains markers and the desubstitution is onto."""
    markers = T.find_markers(i=i, radius=radius, solver="dancing_links")
    assert len(markers) == 1
    M = markers[0]
    rest = WangTileSet([t for k, t in enumerate(T) if k not in M])
    s = next(s for s in range(1, 13) if not rest.solver(s, s).has_solution(solver="dancing_links"))
    T1, alpha = T.find_substitution(M, i=i, radius=radius, side=side, solver="dancing_links")
    print('  markers %s in direction e%s (radius %s, T\\M does not tile %sx%s): %s -> %s tiles'
          % (M, i, radius, s, s, len(T), len(T1)))
    return T1, alpha

U = WangTileSet([tuple(tile) for tile in TILES])
Z = WangTileSet([tuple(tile) for tile in TILES14b])

# 13a has markers only in the direction e1 (vertical stripes), so the chain
# starts by merging columns.
assert not any(U.find_markers(i=2, radius=r, solver="dancing_links") for r in (1, 2))

print('Chain: 13a -> V -> X -> T3')
V, alpha0 = desubstitute(U, 1, 2, "left")
X, alpha1 = desubstitute(V, 2, 2, "right")
T3, alpha2 = desubstitute(X, 1, 1, "left")

# alpha3 is the bijection 14b -> T3 given by is_equivalent (1x1 blocks)
_, vert, horiz, alpha3 = Z.is_equivalent(T3, certificate=True)
print('vert  =', vert)
print('horiz =', horiz)
assert alpha0 * alpha1 * alpha2 * alpha3 == Chi
print('T3 is equivalent to 14b, and alpha0∘alpha1∘alpha2∘alpha3 = Chi')

print('Loop: 14b -> V\' -> X\' -> Y\' -> W\' (as in 14/14b.sage)')
V_, beta0 = desubstitute(Z, 1, 2, "right")
X_, beta1 = desubstitute(V_, 2, 1, "right")
Y_, beta2 = desubstitute(X_, 1, 2, "left")
W_, beta3 = desubstitute(Y_, 2, 1, "right")
_, _, _, beta4 = Z.is_equivalent(W_, certificate=True)
assert beta0 * beta1 * beta2 * beta3 * beta4 == Phi
print('W\' is equivalent to 14b, and beta0∘beta1∘beta2∘beta3∘beta4 = Phi')

print('13a is aperiodic: 13a <-Chi- 14b <-Phi- 14b')
