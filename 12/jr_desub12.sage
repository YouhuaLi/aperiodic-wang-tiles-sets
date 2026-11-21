r"""
JR desub 12 is aperiodic: it is obtained from the Jeandel-Rao set JR11 by one
step of marker desubstitution (merge rows, markers {0, 1}, merged with the row
below), and JR11 is aperiodic (Jeandel and Rao, arXiv:1506.06492).

The desubstitution gives a 2-dimensional morphism Chi from the tilings of
JR desub 12 to the tilings of JR11: every tile of JR desub 12 is replaced by one
tile of JR11 or by a vertical domino of two tiles of JR11.

  * If JR desub 12 had a periodic tiling x, then Chi(x) would be a periodic
    tiling of JR11 (a period of x is mapped to a nonzero period of Chi(x)),
    which is impossible.
  * JR desub 12 tiles the plane: every tiling of JR11 contains markers
    (checked below), so by Labbé's theorem on markers it is the image under
    Chi of a tiling of JR desub 12, followed by a shift.

So JR desub 12 is aperiodic; it is a rewriting of JR11, not a new tiling
system.  JR desub 12 is not on Labbé's chain (arXiv:1808.07768): his T1 uses
the same markers but merges them with the row above (side "left" below, 13
tiles).

Tiles: JR11 as in Labbé arXiv:1808.07768 p.18; JR desub 12 is jr_desub.pkl
(entry 'next') of the aperiodic_wang_tiles_study repository
(kari_exploration/stripes).

Cartesian-like coordinates as in Exercise 3.3: w[i][j] is the letter in column
i (left to right) and row j (bottom to top); a vertical domino with a below b
is [[a,b]].

Run:  sage jr_desub12.sage
"""
from slabbe import Substitution2d, WangTileSet

# JR11 in slabbe's convention (E, N, W, S), colours 0-4 (Labbé, p.18)
JR11 = ["2421", "2220", "1131", "1232", "3133", "0131", "0001", "3102", "0212",
        "1214", "3312"]

# JR desub 12, each tile the string of its colours (right, top, left, bottom).
# Colours on vertical edges (left/right) are A-E, on horizontal edges
# (top/bottom) K-O; a numeric (W, N, S, E) tile (w, n, s, e) of jr_desub.pkl
# becomes 'ABCDE'[e] + 'KLMNO'[n] + 'ABCDE'[w] + 'KLMNO'[s].
TILES = ["BOBN", "AOBL", "BOAM", "AMAL", "DLEL", "DMEM", "ELEN", "CLEL", "ELCM",
         "CMDM", "DMDO", "ENDM"]

# Chi maps every tile of JR desub 12 to a patch of JR11: the tiles 0-3 to a
# vertical domino (a tile of JR11 below a marker 0 or 1), the others to a
# single tile of JR11
Chi = Substitution2d({0: [[4,0]], 1: [[5,0]], 2: [[7,0]], 3: [[6,1]], 4: [[2]], 5: [[3]],
    6: [[4]], 7: [[5]], 8: [[7]], 9: [[8]], 10: [[9]], 11: [[10]]})

def dominoes(w):
    """Horizontal and vertical dominoes of the 2-dimensional word w."""
    h = {(w[i][j], w[i+1][j]) for i in range(len(w) - 1) for j in range(len(w[0]))}
    v = {(w[i][j], w[i][j+1]) for i in range(len(w)) for j in range(len(w[0]) - 1)}
    return h, v

def valid(w, tiles):
    """w is a valid patch of the Wang tiles (E = W across vertical edges, N = S across horizontal ones)."""
    h, v = dominoes(w)
    return all(tiles[a][0] == tiles[b][2] for a, b in h) and all(tiles[a][1] == tiles[b][3] for a, b in v)

Z = WangTileSet([tuple(tile) for tile in JR11])
X = WangTileSet([tuple(tile) for tile in TILES])

# JR11 has markers only in the direction e2 (horizontal stripes): the tiles
# 0 and 1 fill whole rows
assert not any(Z.find_markers(i=1, radius=r, solver="dancing_links") for r in (1, 2, 3))
markers = Z.find_markers(i=2, radius=1, solver="dancing_links")
assert markers == [[0, 1]]
M = markers[0]

# Every tiling of JR11 contains markers: JR11 minus the markers does not tile
# some s x s square
rest = WangTileSet([t for k, t in enumerate(Z) if k not in M])
s = next(s for s in range(1, 13) if not rest.solver(s, s).has_solution(solver="dancing_links"))
print('markers %s in direction e2 (radius 1); JR11 \\ M does not tile %sx%s' % (M, s, s))

# Merging every marker with the tile below it (side "right") gives a set T1
# equivalent to JR desub 12; merging with the tile above gives 13 tiles
T1, alpha0 = Z.find_substitution(M, i=2, radius=1, side="right", solver="dancing_links")
T1_, _ = Z.find_substitution(M, i=2, radius=1, side="left", solver="dancing_links")
print('JR11 -> T1: %s -> %s tiles (with the row above: %s tiles)' % (len(Z), len(T1), len(T1_)))

# alpha1 is the bijection JR desub 12 -> T1 given by is_equivalent (1x1 blocks)
_, vert, horiz, alpha1 = X.is_equivalent(T1, certificate=True)
print('vert  =', vert)
print('horiz =', horiz)
assert alpha0 * alpha1 == Chi
print('T1 is equivalent to JR desub 12, and alpha0∘alpha1 = Chi')

# Chi maps tilings to tilings.  The images of the tiles are valid patches,
# and the images of two neighbours fit together: two horizontal neighbours
# have images of the same height (the tiles 0-3, with 2-high images, are
# exactly those whose left and right colours are A or B, the colours of fused
# edges), and the images of valid dominoes are valid patches of JR11.
assert all(valid(Chi([[a]]), JR11) for a in range(12))
assert all((len(Chi([[a]])[0]) == 2) == (TILES[a][0] in "AB") == (TILES[a][2] in "AB") for a in range(12))
H = [[[a], [b]] for a in range(12) for b in range(12) if valid([[a], [b]], TILES)]
V = [[[a, b]] for a in range(12) for b in range(12) if valid([[a, b]], TILES)]
assert all(valid(Chi(w), JR11) for w in H + V)
print('Chi maps the %s valid horizontal and %s valid vertical dominoes to valid patches of JR11' % (len(H), len(V)))

print('JR desub 12 is aperiodic: JR11 <-Chi- JR desub 12, and JR11 is aperiodic')
