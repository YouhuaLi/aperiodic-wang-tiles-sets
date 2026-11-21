r"""
13c is aperiodic: two steps of marker desubstitution (merge columns, then
rows) lead to a set T2 equivalent to 14a rotated by 90°, and that set is
self-similar: four more desubstitutions (columns, rows, columns, rows) lead
back to it.

13c itself is not self-similar under marker desubstitution: in the
aperiodic_wang_tiles_study repository the whole desubstitution tree of 13c was
computed (radius <= 5, kari_exploration/stripes/self13.py) and 13c lies on no
loop.  Unlike 13a and 13b, no chain of at most four steps reaches a set
equivalent to 14a or 14b without a rotation.  So the certificate is a chain
followed by a loop:

    13c <-Chi- Zrot <-Psi- Zrot

where Zrot is 14a rotated by 90° counterclockwise (a tile (E, N, W, S) becomes
(S, E, N, W)), with its tiles numbered as those of 14a; Chi is the composite
of the two desubstitutions and the bijection Zrot -> T2, and Psi is the
composite of the four desubstitutions of the loop and the bijection
Zrot -> W.  Every desubstitution is recognizable and onto (every tiling
contains markers, checked below), so a periodic tiling of 13c would give a
periodic tiling of Zrot, and Zrot is aperiodic because Psi is expansive in both
directions.  The tilings of 13c are the shifts of the images Chi(t) of the
tilings t of Zrot.

Tiles: lift13.pkl (entry mp14b<0) of the aperiodic_wang_tiles_study repository
(kari_exploration/stripes), with the same colour conversion as 14a and 14b.

Cartesian-like coordinates as in Exercise 3.3: w[i][j] is the letter in column
i (left to right) and row j (bottom to top).

Run:  sage 13c.sage
"""
from slabbe import Substitution2d, WangTileSet

# The Wang tiles written as in the paper: each tile is the string of its
# colours (right, top, left, bottom), i.e. slabbe's convention (E, N, W, S).
# Colours on vertical edges (left/right) are A-E, on horizontal edges
# (top/bottom) K-Q; a numeric (W, N, S, E) tile (w, n, s, e) becomes
# 'ABCDE'[e] + 'KLMNOPQ'[n] + 'ABCDE'[w] + 'KLMNOPQ'[s].
TILES = ["COAM", "BOAN", "DNBO", "COBO", "AKCK", "ENCO", "BKDK", "DKDL", "DMDO",
         "ENDN", "DODN", "BLEK", "CLEL"]
TILES14a = ["CKAN", "ALAK", "BLAN", "CNBN", "CNCM", "APBP", "COCQ", "APCO", "BPCQ",
            "DMDK", "EMDN", "DNDL", "DODP", "DQEP"]
TILESrot = [t[3] + t[0] + t[1] + t[2] for t in TILES14a]
A14 = range(14)

# The chain: Chi maps every tile of Zrot to a patch of 13c
Chi = Substitution2d({0: [[7,6],[10,3]], 1: [[7,11],[10,2]], 2: [[7,11],[10,3]],
    3: [[7,4],[8,0]], 4: [[6,4],[2,1]], 5: [[12],[5]], 6: [[6],[3]], 7: [[11],[2]],
    8: [[11],[3]], 9: [[10,2]], 10: [[10,3]], 11: [[10,5]], 12: [[9]], 13: [[5]]})

# The loop: the self-similarity Psi of Zrot
Psi = Substitution2d({0: [[1,0,7],[0,4,6],[11,10,13]], 1: [[1,2,5],[0,4,7],[11,9,12]],
    2: [[1,2,5],[0,4,8],[11,10,13]], 3: [[2,3,7],[3,4,6],[11,10,13]],
    4: [[2,3,7],[4,4,6],[9,10,13]], 5: [[2,5],[3,7],[11,12]], 6: [[0,7],[4,6],[10,13]],
    7: [[2,5],[4,7],[9,12]], 8: [[2,5],[4,8],[10,13]], 9: [[0,4,7],[11,9,12]],
    10: [[0,4,8],[11,10,13]], 11: [[2,3,7],[11,11,12]], 12: [[0,7],[11,12]],
    13: [[3,7],[11,12]]})

def dominoes(w):
    """Horizontal and vertical dominoes of the 2-dimensional word w."""
    h = {(w[i][j], w[i+1][j]) for i in range(len(w) - 1) for j in range(len(w[0]))}
    v = {(w[i][j], w[i][j+1]) for i in range(len(w)) for j in range(len(w[0]) - 1)}
    return h, v

def valid(w, tiles):
    """w is a valid patch of the Wang tiles (E = W across vertical edges, N = S across horizontal ones)."""
    h, v = dominoes(w)
    return all(tiles[a][0] == tiles[b][2] for a, b in h) and all(tiles[a][1] == tiles[b][3] for a, b in v)

# Psi is expansive in both directions (blocks of 2 or 3 columns and 2 or 3
# rows), and Chi(Psi^n(a)) is a valid patch of 13c for every tile a of Zrot:
# 13c admits arbitrarily large valid patches, so its tilings space is not empty.
assert all(len(Psi([[a]])) in (2, 3) and len(Psi([[a]])[0]) in (2, 3) for a in A14)
for a in A14:
    w = [[a]]
    for n in range(3):
        w = Psi(w)
        assert valid(w, TILESrot) and valid(Chi(w), TILES)
print('Psi^n(a) and Chi(Psi^n(a)) are valid patches for every tile a of Zrot and n <= 3')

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
Z = WangTileSet([tuple(tile) for tile in TILES14a])
Zrot = WangTileSet([tuple(tile) for tile in TILESrot])

# 13c has markers only in the direction e1 (vertical stripes), so the chain
# starts by merging columns.
assert not any(U.find_markers(i=2, radius=r, solver="dancing_links") for r in (1, 2))

print('Chain: 13c -> V -> T2')
V, alpha0 = desubstitute(U, 1, 1, "left")
T2, alpha1 = desubstitute(V, 2, 2, "left")

# T2 is equivalent to 14a rotated by 90°, not to 14a; alpha2 is the bijection
# Zrot -> T2 given by is_equivalent (1x1 blocks)
assert not T2.is_equivalent(Z) and T2.is_equivalent(Zrot)
_, vert, horiz, alpha2 = Zrot.is_equivalent(T2, certificate=True)
print('vert  =', vert)
print('horiz =', horiz)
assert alpha0 * alpha1 * alpha2 == Chi
print('T2 is equivalent to 14a rotated by 90°, and alpha0∘alpha1∘alpha2 = Chi')

print('Loop: Zrot -> V\' -> X\' -> Y\' -> W\'')
V_, beta0 = desubstitute(Zrot, 1, 1, "right")
X_, beta1 = desubstitute(V_, 2, 1, "right")
Y_, beta2 = desubstitute(X_, 1, 1, "left")
W_, beta3 = desubstitute(Y_, 2, 1, "left")
_, _, _, beta4 = Zrot.is_equivalent(W_, certificate=True)
assert beta0 * beta1 * beta2 * beta3 * beta4 == Psi
print('W\' is equivalent to Zrot, and beta0∘beta1∘beta2∘beta3∘beta4 = Psi')

print('13c is aperiodic: 13c <-Chi- Zrot <-Psi- Zrot')
