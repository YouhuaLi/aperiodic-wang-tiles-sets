r"""
14a is self-similar: two steps of marker desubstitution (merge columns, then
rows) lead back to 14a up to a 180° rotation.  The loop gives a map F on
patches: rotate the patch by 180°, then replace every tile a by the block F0(a)
(the "loop rules" of https://dalaoli.dev/en/wang-tiles/14a/).  Because of the
rotation F is not a letter-by-letter substitution, but F∘F is: the two
rotations cancel.  So Phi = F∘F, a 2-dimensional substitution whose blocks
have sides of Fibonacci lengths 2 and 3, area growth φ⁴. 

Tiles, F0 and the tile numbers are those of https://dalaoli.dev/en/wang-tiles/14a/
(exported by the site's wang_data.py from this repository's prover).

Cartesian-like coordinates as in Exercise 3.3: w[i][j] is the letter in column
i (left to right) and row j (bottom to top).  A horizontal domino (a b), a left
of b, is the word [[a],[b]]; a vertical domino with a below b is [[a,b]].
Below, H holds pairs (left, right) and V holds pairs (bottom, top).

Run:  sage 14a.sage
"""
from slabbe import Substitution2d

# The Wang tiles of 14a written as in the paper: each tile is the string of
# its colours (right, top, left, bottom), i.e. slabbe's convention (E, N, W, S).
# Colours on vertical edges (left/right) are A-E, on horizontal edges
# (top/bottom) K-Q; the site's numeric (W, N, S, E) tile (w, n, s, e) becomes
# 'ABCDE'[e] + 'KLMNOPQ'[n] + 'ABCDE'[w] + 'KLMNOPQ'[s].
TILES = ["CKAN", "ALAK", "BLAN", "CNBN", "CNCM", "APBP", "COCQ", "APCO", "BPCQ",
         "DMDK", "EMDN", "DNDL", "DODP", "DQEP"]
A = range(14)

# One loop: F(w) = F0(w rotated by 180°)
F0 = Substitution2d({0: [[9,4],[12,7]], 1: [[11,0],[12,7]], 2: [[11,3],[12,7]],
    3: [[10,4],[13,8]], 4: [[10,4],[13,6]], 5: [[11,2]], 6: [[9,4]], 7: [[11,0]],
    8: [[11,3]], 9: [[0],[7]], 10: [[3],[7]], 11: [[2],[5]], 12: [[1]], 13: [[2]]})

def rot180(w):
    return [[w[len(w)-1-i][len(w[0])-1-j] for j in range(len(w[0]))] for i in range(len(w))]

def F(w):
    return F0(rot180(w))

# Two loops: the substitution Phi = F∘F
Phi = Substitution2d({0: [[11,0,1],[10,4,0],[13,6,7]], 1: [[11,0,1],[9,4,2],[12,7,5]],
    2: [[11,0,1],[10,4,2],[13,8,5]], 3: [[11,3,2],[10,4,3],[13,6,7]],
    4: [[9,4,2],[10,4,3],[13,6,7]], 5: [[11,3,2],[12,7,5]], 6: [[10,4,0],[13,6,7]],
    7: [[9,4,2],[12,7,5]], 8: [[10,4,2],[13,8,5]], 9: [[11,0],[9,4],[12,7]],
    10: [[11,0],[10,4],[13,8]], 11: [[11,2],[11,3],[12,7]], 12: [[11,0],[12,7]],
    13: [[11,3],[12,7]]})

# The sets H and V (found with list_dominoes, checked three more ways below)
H = {(0,4), (0,7), (1,0), (1,2), (2,3), (2,5), (3,4), (3,7), (4,4), (4,6),
     (4,7), (4,8), (5,1), (5,2), (6,4), (7,0), (7,2), (8,3), (9,10), (9,12),
     (10,13), (11,9), (11,10), (11,11), (11,12), (12,11), (13,9), (13,10), (13,11)}
V = {(0,1), (0,9), (1,11), (2,11), (3,2), (3,10), (4,0), (4,2), (4,3), (4,10),
     (5,12), (6,7), (7,5), (7,12), (7,13), (8,5), (8,13), (9,4), (10,4), (11,0),
     (11,2), (11,3), (12,7), (13,6), (13,8)}
assert len(H) == 29 and len(V) == 25

def dominoes(w):
    """Horizontal and vertical dominoes of the 2-dimensional word w."""
    h = {(w[i][j], w[i+1][j]) for i in range(len(w) - 1) for j in range(len(w[0]))}
    v = {(w[i][j], w[i][j+1]) for i in range(len(w)) for j in range(len(w[0]) - 1)}
    return h, v

def valid(w):
    """w is a valid patch of the Wang tiles (E = W across vertical edges, N = S across horizontal ones)."""
    h, v = dominoes(w)
    return all(TILES[a][0] == TILES[b][2] for a, b in h) and all(TILES[a][1] == TILES[b][3] for a, b in v)

# 5. Self-similarity of 14a by desubstitution, as in Section 4.4 of the paper
# (pages 30-31, where Z is desubstituted twice, by FindMarkers followed by
# FindSubstitution, until a set equivalent to Z is reached).
#
# For 14a two desubstitutions (merge columns, then rows) do not give a set
# equivalent to 14a but one equivalent to its 180° rotation: this is the
# rotation in the loop F above.  Two more steps cancel the rotation, so after
# four desubstitutions we get a set W equivalent to 14a, and the composite of
# the four morphisms and the bijection Z -> W is Phi = F∘F.
#
# So there are five alphas but only four desubstitutions.  alpha0, ..., alpha3
# merge blocks (columns, rows, columns, rows); alpha4 is not a fifth step but
# the bijection given by is_equivalent: W uses its own colour names ('DAA',
# ...) and tile numbers, and alpha4 maps every tile of Z to one tile of W
# (1x1 blocks), so that alpha0∘...∘alpha4 is a substitution on the alphabet of
# 14a that can be compared with Phi.  In the paper Z16 needs two
# desubstitutions plus the bijection alpha2 (alpha0∘alpha1∘alpha2 = Phi); beta
# below plays the same role after two steps (alpha0∘alpha1∘beta = F0).
from slabbe import WangTileSet

def desubstitute(T, i, radius, side):
    """FindMarkers then FindSubstitution in the direction e_i."""
    markers = T.find_markers(i=i, radius=radius, solver="dancing_links")
    assert len(markers) == 1
    M = markers[0]
    T1, alpha = T.find_substitution(M, i=i, radius=radius, side=side, solver="dancing_links")
    print('  markers %s in direction e%s (radius %s): %s -> %s tiles' % (M, i, radius, len(T), len(T1)))
    return T1, alpha

Z = WangTileSet([tuple(tile) for tile in TILES])

print('Steps 1-2: Z -> V -> W1')
V, alpha0 = desubstitute(Z, 1, 2, "right")
W1, alpha1 = desubstitute(V, 2, 1, "left")

# W1 is not equivalent to Z, but to Z rotated by 180°: a tile (E, N, W, S)
# becomes (W, S, E, N)
Zrot = WangTileSet([(t[2], t[3], t[0], t[1]) for t in TILES])
assert not W1.is_equivalent(Z) and W1.is_equivalent(Zrot)
_, _, _, beta = Zrot.is_equivalent(W1, certificate=True)
# with the tiles of Zrot numbered as those of Z, alpha0∘alpha1∘beta is F0
assert alpha0 * alpha1 * beta == F0
print('W1 is equivalent to 14a rotated by 180°, and alpha0∘alpha1∘beta = F0')

print('Steps 3-4: W1 -> X -> W')
X, alpha2 = desubstitute(W1, 1, 2, "left")
W, alpha3 = desubstitute(X, 2, 1, "right")

_, vert, horiz, alpha4 = Z.is_equivalent(W, certificate=True)
print('vert  =', vert)
print('horiz =', horiz)
print('alpha4 =', alpha4)
assert alpha0 * alpha1 * alpha2 * alpha3 * alpha4 == Phi
print('alpha0∘alpha1∘alpha2∘alpha3∘alpha4 = Phi')

print('W.is_equivalent(Z):', W.is_equivalent(Z))
