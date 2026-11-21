r"""
Labbé's chain of marker desubstitutions for the Jeandel-Rao set JR11,

    T0 = JR11 -> T1 -> T2 -> T3 -> T4' -> T5 -> T6 -> ... -> T12 = U,

from S. Labbé, "Substitutive structure of Jeandel-Rao aperiodic tilings",
Discrete Comput. Geom. 65 (2021), arXiv:1808.07768.  The markers, directions,
merging sides and radii are those given in the paper.  The sizes are

    11, 13, 20, 24, 30, 29, 29, 20, 20, 22, 18, 21, 19.

  * T0 -> T4': four desubstitutions in the direction e2 (merge rows).  The step
    T3 -> T4' needs radius 3 and merges the markers with the row below
    (side "right"); the others merge with the row above (side "left").
  * T4' -> T5: not a plain marker desubstitution.  JR11 has tilings with a
    horizontal "fault line" which are not in the image of the chain; Labbé
    removes them and adds decorations to the tiles.  T5 is copied from the
    paper.
  * T5 -> T6: a shear (slabbe's WangTileSet.shear, radius 2).
  * T6 -> T12: six desubstitutions, alternating the directions e1 and e2.
    T12 is Labbé's self-similar set U (19 tiles).

Every desubstitution is checked: the given marker set M is one of the marker
sets found by FindMarkers, and T minus M does not tile some s x s square, so
every tiling of T contains markers and the desubstitution is onto.

Tiles are strings of their colours in slabbe's convention (right, top, left,
bottom).  The sets are written to jr_labbe_chain.json next to this file.

Run:  sage jr_labbe_chain.sage
"""
import json, os, time
from slabbe import WangTileSet

DL = "dancing_links"
t0 = time.time()

# JR11 in slabbe's convention (E, N, W, S), colours 0-4 (Labbé, p.18)
JR11 = ["2421", "2220", "1131", "1232", "3133", "0131", "0001", "3102", "0212",
        "1214", "3312"]

# T5 of the paper: decorated tiles (each colour is a string)
T5_TILES = [(2113, 5, 2130, 1), (2130, 1, 2103, 5), (2133, 1, 2113, 1), (2113, 5, 2330, 0),
    (2130, 6, 2300, 0), (2103, 5, 2310, 0), (2310, 1, 2033, 6), (2300, 1, 2033, 6),
    (2300, 0, 2030, 6), (2030, 1, 2103, 0), (2033, 1, 2113, 0), (2330, 1, 2133, 6),
    (2330, 0, 2130, 6), (21113, 5, 21330, 1), (21130, 6, 21300, 1), (21103, 5, 21310, 1),
    (21310, 1, 21033, 5), (21310, 0, 21030, 5), (21300, 1, 21033, 5), (21300, 0, 21030, 5),
    (21030, 1, 21103, 1), (21033, 1, 21113, 1), (21330, 0, 21130, 1), (21330, 0, 21130, 5),
    (21130, 6, 23300, 0), (21030, 6, 23100, 0), (23100, 0, 20330, 6), (20330, 0, 21130, 0),
    (23300, 0, 21330, 6)]

# (direction i, markers M, side, radius) of the steps T0 -> T4' and T6 -> T12
STEPS_A = [(2, [0, 1], "left", 1), (2, [8, 9, 10, 11, 12], "left", 1),
           (2, list(range(8, 20)), "left", 2), (2, [0, 1, 2, 3], "right", 3)]
STEPS_B = [(1, [1, 6, 7, 8, 11, 12, 16, 17, 18, 19, 23, 26, 28], "left", 1),
           (1, list(range(7)), "right", 1), (2, [0, 1, 2, 7, 8, 9, 10, 11], "right", 2),
           (1, [0, 1, 2, 3, 9, 10, 11, 12, 13], "right", 1), (2, [0, 4, 5, 6, 7, 8], "right", 2),
           (1, [0, 1, 2, 9, 10, 11], "right", 1)]

def desubstitute(T, i, M, side, radius):
    """FindSubstitution with the markers M in the direction e_i, after checking
    that M is a marker set and that every tiling of T contains markers."""
    markers = [sorted(m) for m in T.find_markers(i=i, radius=radius, solver=DL)]
    assert M in markers, (M, markers)
    rest = WangTileSet([t for k, t in enumerate(T) if k not in M])
    s = next(s for s in range(1, 13) if not rest.solver(s, s).has_solution(solver=DL))
    T1, omega = T.find_substitution(M=M, i=i, side=side, radius=radius, solver=DL)
    print('  markers %s in direction e%s (radius %s, side %s, T\\M does not tile %sx%s)'
          % (M, i, radius, side, s, s))
    return T1, omega

chain = {}
def record(name, T):
    chain[name] = T
    print('[%3ds] %s: %s tiles' % (time.time() - t0, name, len(T)))

T = WangTileSet([tuple(t) for t in JR11])
record('T0', T)
for k, (i, M, side, radius) in enumerate(STEPS_A):
    T, _ = desubstitute(T, i, M, side, radius)
    record('T%s' % (k + 1) + ("'" if k == 3 else ''), T)

T = WangTileSet([[str(a) for a in t] for t in T5_TILES])
record('T5', T)
T = T.shear(radius=2, solver=DL)[0]
record('T6', T)
for k, (i, M, side, radius) in enumerate(STEPS_B):
    T, _ = desubstitute(T, i, M, side, radius)
    record('T%s' % (k + 7), T)

sizes = [len(T) for T in chain.values()]
assert sizes == [11, 13, 20, 24, 30, 29, 29, 20, 20, 22, 18, 21, 19], sizes
print('sizes', sizes, 'as in the paper')

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'jr_labbe_chain.json')
json.dump({name: [list(map(str, t)) for t in T] for name, T in chain.items()}, open(out, 'w'))
print('written', out)
