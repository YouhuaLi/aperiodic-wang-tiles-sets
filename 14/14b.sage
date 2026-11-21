r"""
14b is self-similar: four steps of marker desubstitution (merge columns, rows,
columns, rows) lead back to 14b itself, without any rotation.  The composite of
the four morphisms is a 2-dimensional substitution Phi on the 14 letters of
14b whose blocks have sides of Fibonacci lengths 2 and 3, area growth φ⁴.

There is also a shorter loop of three steps (columns, rows, rows) that leads
back to 14b rotated by 90°; it is checked at the end.  Because of the rotation
it gives a map F on patches (rotate, then substitute) and only F^4 is a
letter-by-letter substitution, so Phi is the more convenient certificate.

Tiles: c14b.pkl of the aperiodic_wang_tiles_study repository (kari_exploration/
stripes), in the same numbering and with the same colour conversion as 14a.

Cartesian-like coordinates as in Exercise 3.3: w[i][j] is the letter in column
i (left to right) and row j (bottom to top).

Run:  sage 14b.sage
"""
from slabbe import Substitution2d, WangTileSet

# The Wang tiles of 14b written as in the paper: each tile is the string of
# its colours (right, top, left, bottom), i.e. slabbe's convention (E, N, W, S).
# Colours on vertical edges (left/right) are A-E, on horizontal edges
# (top/bottom) K-Q; a numeric (W, N, S, E) tile (w, n, s, e) of c14b.pkl becomes
# 'ABCDE'[e] + 'KLMNOPQ'[n] + 'ABCDE'[w] + 'KLMNOPQ'[s].
TILES = ["AKBL", "BKBM", "BKCK", "CNDK", "DNDO", "BODK", "CPAQ", "DPBQ", "DPCP",
         "BQAQ", "EKEN", "ELEK", "EMEO", "EQEP"]
A = range(14)

# One loop (four desubstitutions): the substitution Phi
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

def valid(w):
    """w is a valid patch of the Wang tiles (E = W across vertical edges, N = S across horizontal ones)."""
    h, v = dominoes(w)
    return all(TILES[a][0] == TILES[b][2] for a, b in h) and all(TILES[a][1] == TILES[b][3] for a, b in v)

# Phi is expansive in both directions: every block is 2 or 3 columns wide and
# 2 or 3 rows high, and Phi^n(a) is a valid patch for every tile a.  So 14b
# admits arbitrarily large valid patches, hence (by compactness) a tiling of
# the plane: the tilings space of 14b is not empty.
assert all(len(Phi([[a]])) in (2, 3) and len(Phi([[a]])[0]) in (2, 3) for a in A)
for a in A:
    w = [[a]]
    for n in range(3):
        w = Phi(w)
        assert valid(w)
print('Phi^n(a) is a valid patch for every tile a and n <= 3')

# Self-similarity of 14b by desubstitution, as in Section 4.4 of the paper
# (pages 30-31, where Z is desubstituted twice, by FindMarkers followed by
# FindSubstitution, until a set equivalent to Z is reached).
#
# Here four desubstitutions (merge columns, rows, columns, rows) give a set W
# equivalent to 14b.  As in 14a there are five alphas but only four
# desubstitutions: alpha4 is the bijection given by is_equivalent, which maps
# every tile of Z to one tile of W (1x1 blocks), so that alpha0∘...∘alpha4 is a
# substitution on the alphabet of 14b that can be compared with Phi.

def desubstitute(T, i, radius, side):
    """FindMarkers then FindSubstitution in the direction e_i."""
    markers = T.find_markers(i=i, radius=radius, solver="dancing_links")
    assert len(markers) == 1
    M = markers[0]
    T1, alpha = T.find_substitution(M, i=i, radius=radius, side=side, solver="dancing_links")
    print('  markers %s in direction e%s (radius %s): %s -> %s tiles' % (M, i, radius, len(T), len(T1)))
    return T1, alpha

Z = WangTileSet([tuple(tile) for tile in TILES])

print('Steps 1-4: Z -> V -> X -> Y -> W')
V, alpha0 = desubstitute(Z, 1, 2, "right")
X, alpha1 = desubstitute(V, 2, 1, "right")
Y, alpha2 = desubstitute(X, 1, 2, "left")
W, alpha3 = desubstitute(Y, 2, 1, "right")

_, vert, horiz, alpha4 = Z.is_equivalent(W, certificate=True)
print('vert  =', vert)
print('horiz =', horiz)
print('alpha4 =', alpha4)
assert alpha0 * alpha1 * alpha2 * alpha3 * alpha4 == Phi
print('alpha0∘alpha1∘alpha2∘alpha3∘alpha4 = Phi')

print('W.is_equivalent(Z):', W.is_equivalent(Z))

# The shorter loop: three desubstitutions (merge columns, rows, rows) give a
# set W2 that is not equivalent to Z but to Z rotated by 90° counterclockwise:
# a tile (E, N, W, S) becomes (S, E, N, W).  With the tiles of Zrot numbered as
# those of Z, alpha0'∘alpha1'∘alpha2'∘beta is F0, and the map on patches is
# F(w) = F0(w rotated by 90° counterclockwise).
F0 = Substitution2d({0: [[8,13,7],[4,10,3]], 1: [[8,13,7],[4,10,5]], 2: [[8,13,7],[3,10,5]],
    3: [[7,13,6],[3,10,2]], 4: [[7,13,9],[5,12,1]], 5: [[7,13,7],[3,10,5]],
    6: [[13,6],[10,2]], 7: [[13,9],[12,1]], 8: [[13,9],[11,0]], 9: [[13,7],[10,5]],
    10: [[2,11,0]], 11: [[3,10,2]], 12: [[5,12,1]], 13: [[11,0]]})

def rot90(w):
    """w rotated by 90° counterclockwise: column i of the result is row len(w[0])-1-i of w."""
    return [[w[j][len(w[0])-1-i] for j in range(len(w))] for i in range(len(w[0]))]

def F(w):
    return F0(rot90(w))

print('Shorter loop: Z -> V2 -> X2 -> W2')
V2, alpha0_ = desubstitute(Z, 1, 2, "left")
X2, alpha1_ = desubstitute(V2, 2, 1, "left")
W2, alpha2_ = desubstitute(X2, 2, 1, "left")

Zrot = WangTileSet([(t[3], t[0], t[1], t[2]) for t in TILES])
assert not W2.is_equivalent(Z) and W2.is_equivalent(Zrot)
_, _, _, beta = Zrot.is_equivalent(W2, certificate=True)
assert alpha0_ * alpha1_ * alpha2_ * beta == F0
print('W2 is equivalent to 14b rotated by 90°, and alpha0∘alpha1∘alpha2∘beta = F0')

# F maps valid patches to valid patches (checked on the patches Phi^2(a))
assert all(valid(F(Phi(Phi([[a]])))) for a in A)
print('F maps the valid patches Phi^2(a) to valid patches')
