r"""
12b is aperiodic: three steps of marker desubstitution (merge rows each time,
markers merged with the row above) lead to a set equivalent to Labbé's T3, the
third set of his chain for the Jeandel-Rao set JR11 (arXiv:1808.07768), which
JR11 reaches by three desubstitutions of the same kind.  So

    12b <-Chi- T3 -Psi-> JR11

where Chi is the composite of the three desubstitutions of 12b and the
bijection T3 -> (end of the chain), and Psi is the composite of the three
desubstitutions of JR11.  Every tile of T3 is sent by Chi (and by Psi) to one
tile or to a vertical column of four tiles.

  * Every desubstitution is recognizable and onto (every tiling contains
    markers, checked below), so every tiling of 12b is, up to a shift,
    Chi(t) for a unique tiling t of T3.  If 12b had a periodic tiling, t would
    be periodic, and Psi(t) would be a periodic tiling of JR11 (a period of t
    is mapped to a nonzero period of Psi(t)).  This is impossible: JR11 is
    aperiodic (Jeandel and Rao, arXiv:1506.06492).
  * 12b tiles the plane: JR11 tiles the plane, every tiling of JR11 is Psi(t)
    up to a shift for a tiling t of T3, and Chi(t) is a tiling of 12b.

So 12b is aperiodic.  Like JR desub 12, it is a rewriting of JR11 (both are
images of the tilings of T3), not a new tiling system.  Unlike JR desub 12 it
is not in the marker desubstitution tree of JR11 (4 levels, checked in the
repository below), and its chain meets Labbé's only at T3: the intermediate
sets V and W are not equivalent to T1 and T2.  Unlike 12a, every step uses
the same radius as Labbé's (1, 1, 2), and the chain has the same sizes as his
except for one more tile in the first set (12, 14, 20, 24 against 11, 13, 20,
24).

Tiles: 5_5[2] of recolor12_open_20261118.pkl in the aperiodic_wang_tiles_study
repository (kari_exploration/rotation, a recolouring of the Jeandel-Rao
geometry with 12 tiles; see the FINDINGS.md there, section "12 块重新着色搜索").

Cartesian-like coordinates as in Exercise 3.3: w[i][j] is the letter in column
i (left to right) and row j (bottom to top); a vertical column with a at the
bottom is [[a,b,c,d]].

Run:  sage 12b.sage
"""
from slabbe import Substitution2d, WangTileSet

# JR11 in slabbe's convention (E, N, W, S), colours 0-4 (Labbé, p.18)
JR11 = ["2421", "2220", "1131", "1232", "3133", "0131", "0001", "3102", "0212",
        "1214", "3312"]

# 12b, each tile the string of its colours (right, top, left, bottom).
# Colours on vertical edges (left/right) are A-E, on horizontal edges
# (top/bottom) K-O; a numeric (W, N, S, E) tile (w, n, s, e) of the pickle
# becomes 'ABCDE'[e] + 'KLMNO'[n] + 'ABCDE'[w] + 'KLMNO'[s].
TILES = ["AKAM", "ALAN", "BLBK", "BLEL", "CMEM", "DLBL", "DLCL", "DMEM", "DNDM",
         "EMDL", "EMEO", "EOBL"]

# Chi maps every tile of T3 to a patch of 12b, Psi to a patch of JR11: the
# tiles 0-3 to a single tile, the others to a column of four tiles
Chi = Substitution2d({0: [[10]], 1: [[7]], 2: [[8]], 3: [[9]], 4: [[0,2,3,3]], 5: [[0,2,3,9]],
    6: [[0,2,3,6]], 7: [[0,2,9,4]], 8: [[0,2,9,7]], 9: [[0,2,5,9]], 10: [[0,2,5,11]],
    11: [[0,2,11,10]], 12: [[1,3,3,9]], 13: [[1,3,3,6]], 14: [[1,3,9,8]], 15: [[1,3,6,9]],
    16: [[1,9,4,7]], 17: [[1,9,7,7]], 18: [[1,9,7,8]], 19: [[1,5,9,7]], 20: [[1,5,11,10]],
    21: [[1,11,10,4]], 22: [[1,11,10,7]], 23: [[1,11,10,8]]})
Psi = Substitution2d({0: [[4]], 1: [[5]], 2: [[6]], 3: [[7]], 4: [[0,9,3,3]], 5: [[0,9,3,7]],
    6: [[0,9,3,8]], 7: [[0,9,7,2]], 8: [[0,9,7,5]], 9: [[0,9,8,7]], 10: [[0,9,8,10]],
    11: [[0,9,10,4]], 12: [[1,3,3,7]], 13: [[1,3,3,8]], 14: [[1,3,7,6]], 15: [[1,3,8,7]],
    16: [[1,7,2,5]], 17: [[1,7,5,5]], 18: [[1,7,5,6]], 19: [[1,8,7,5]], 20: [[1,8,10,4]],
    21: [[1,10,4,2]], 22: [[1,10,4,5]], 23: [[1,10,4,6]]})

def dominoes(w):
    """Horizontal and vertical dominoes of the 2-dimensional word w."""
    h = {(w[i][j], w[i+1][j]) for i in range(len(w) - 1) for j in range(len(w[0]))}
    v = {(w[i][j], w[i][j+1]) for i in range(len(w)) for j in range(len(w[0]) - 1)}
    return h, v

def valid(w, tiles):
    """w is a valid patch of the Wang tiles (E = W across vertical edges, N = S across horizontal ones)."""
    h, v = dominoes(w)
    return all(tiles[a][0] == tiles[b][2] for a, b in h) and all(tiles[a][1] == tiles[b][3] for a, b in v)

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
Z = WangTileSet([tuple(tile) for tile in JR11])

print('Chain of JR11 (Labbé): JR11 -> T1 -> T2 -> T3')
T1, beta0 = desubstitute(Z, 2, 1, "left")
T2, beta1 = desubstitute(T1, 2, 1, "left")
T3, beta2 = desubstitute(T2, 2, 2, "left")
assert beta0 * beta1 * beta2 == Psi
print('beta0∘beta1∘beta2 = Psi')

# 12b has markers only in the direction e2 (horizontal stripes)
assert not any(U.find_markers(i=1, radius=r, solver="dancing_links") for r in (1, 2, 3, 4))

print('Chain: 12b -> V -> W -> X')
V, alpha0 = desubstitute(U, 2, 1, "left")
W, alpha1 = desubstitute(V, 2, 1, "left")
X, alpha2 = desubstitute(W, 2, 2, "left")
assert not V.is_equivalent(T1) and not W.is_equivalent(T2)

# alpha3 is the bijection T3 -> X given by is_equivalent (1x1 blocks)
_, vert, horiz, alpha3 = T3.is_equivalent(X, certificate=True)
print('vert  =', vert)
print('horiz =', horiz)
assert alpha0 * alpha1 * alpha2 * alpha3 == Chi
print('X is equivalent to T3, and alpha0∘alpha1∘alpha2∘alpha3 = Chi')

# Chi and Psi map tilings of T3 to tilings.  The images of the tiles are valid
# patches, two horizontal neighbours have images of the same height, and the
# images of valid dominoes are valid patches.
L3 = list(T3)
H = [[[a], [b]] for a in range(24) for b in range(24) if valid([[a], [b]], L3)]
V2 = [[[a, b]] for a in range(24) for b in range(24) if valid([[a, b]], L3)]
for F, tiles, name in ((Chi, TILES, '12b'), (Psi, JR11, 'JR11')):
    assert all(valid(F([[a]]), tiles) for a in range(24))
    assert all(len(F([w[0]])[0]) == len(F([w[1]])[0]) for w in H)
    assert all(valid(F(w), tiles) for w in H + V2)
    print('it maps the %s valid horizontal and %s valid vertical dominoes of T3 to valid patches of %s'
          % (len(H), len(V2), name))

print('12b is aperiodic: 12b <-Chi- T3 -Psi-> JR11, and JR11 is aperiodic')
