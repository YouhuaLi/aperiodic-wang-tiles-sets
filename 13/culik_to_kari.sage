r"""
One step of marker desubstitution takes Culik's 13 tiles to Kari's 14 tiles.

Culik's set (Discrete Math. 160 (1996)) and Kari's set (same volume) are both
built from Kari's multiplication tiles.  A tile with left carry w, top digit n,
bottom digit s and right carry e belongs to a row that multiplies by q:

    q * n + w = s + e,

so reading a tiling downwards, every row multiplies the real number encoded
by the row above it (the mean of its digits) by q.

  * Culik 13: q = 3 (6 tiles, carries 0, -1, -2) and q = 1/2 (7 tiles,
    carries 0, 1/2; the digit z = "0'" is a second 0, Culik's trick that
    saves one tile).
  * Kari 14:  q = 2 (4 tiles, carries 0, -1) and q = 2/3 (10 tiles, carries
    -1/3, 0, 1/3, 2/3).

A x3 row turns a number in [1/3, 2/3] (top digits 0, 1) into one in [1, 2]
(bottom digits 1, 2), and no x3 row produces a number in [1/3, 2/3].  So two
x3 rows are never adjacent: the x3 tiles are markers in the direction e2
(they form whole rows, never two adjacent rows).  Desubstituting them, merged
with the row above (always a x1/2 row), gives 14 tiles:

  * 10 vertical dominoes "x1/2 tile above a x3 tile", a row multiplying by
    (1/2) * 3 = 3/2 (reading downwards);
  * 4 single x1/2 tiles.

Reading upwards inverts the multipliers: 3/2 -> 2/3 and 1/2 -> 2.  Indeed,
up to colour renaming, the 14 tiles are Kari's 14 tiles reflected in a
horizontal line (checked below; without the reflection they are not
equivalent).

Consequences (Labbé's theorem on markers, arXiv:1808.07768): every tiling of
Culik 13 contains markers (checked below), so it is, up to a shift, the image
omega(t) of a unique tiling t of the 14 tiles, and omega maps tilings onto
tilings.  The tilings of Culik 13 are therefore in bijection, up to a shift,
with the tilings of Kari 14 reflected in a horizontal line.  This holds for
every tiling, whatever the real number it starts from.  In particular Culik 13
is aperiodic because Kari 14 is.  In other words, Culik's set is Kari's set
with every x2/3 row split into a x1/2 row and a x3 row.

Cartesian-like coordinates as in Exercise 3.3 of Labbé's notes: a vertical
domino with a at the bottom and b on top is [[a, b]].

Run:  sage culik_to_kari.sage
"""
from slabbe import WangTileSet

F = lambda a, b=1: QQ(a) / QQ(b)      # exact rationals

# tiles as (left carry, top digit, bottom digit, right carry); a carry is (q, c)
Z = 'z'                       # Culik's 0', a second digit 0
CULIK = [((3, F(-2)), 1, 1, (3, F(0))), ((3, F(-2)), 1, 2, (3, F(-1))), ((3, F(-1)), 0, 1, (3, F(-2))),
         ((3, F(-1)), 1, 2, (3, F(0))), ((3, F(0)), 0, 1, (3, F(-1))), ((3, F(0)), 0, 2, (3, F(-2))),
         ((F(1, 2), F(0)), 2, 1, (F(1, 2), F(0))), ((F(1, 2), F(1, 2)), 2, 1, (F(1, 2), F(1, 2))),
         ((F(1, 2), F(0)), 1, 0, (F(1, 2), F(1, 2))), ((F(1, 2), F(0)), 1, Z, (F(1, 2), F(1, 2))),
         ((F(1, 2), F(1, 2)), 1, 1, (F(1, 2), F(0))), ((F(1, 2), F(0)), Z, 0, (F(1, 2), F(0))),
         ((F(1, 2), F(1, 2)), Z, 0, (F(1, 2), F(1, 2)))]
KARI = [((2, F(-1)), 1, 1, (2, F(0))), ((2, F(-1)), 1, 2, (2, F(-1))), ((2, F(0)), 0, 1, (2, F(-1))),
        ((2, F(0)), 1, 2, (2, F(0))),
        ((F(2, 3), F(-1, 3)), 1, 0, (F(2, 3), F(1, 3))), ((F(2, 3), F(-1, 3)), 2, 1, (F(2, 3), F(0))),
        ((F(2, 3), F(0)), 1, 0, (F(2, 3), F(2, 3))), ((F(2, 3), F(0)), 1, 1, (F(2, 3), F(-1, 3))),
        ((F(2, 3), F(0)), 2, 1, (F(2, 3), F(1, 3))), ((F(2, 3), F(1, 3)), 1, 1, (F(2, 3), F(0))),
        ((F(2, 3), F(1, 3)), 2, 1, (F(2, 3), F(2, 3))), ((F(2, 3), F(1, 3)), 2, 2, (F(2, 3), F(-1, 3))),
        ((F(2, 3), F(2, 3)), 1, 1, (F(2, 3), F(1, 3))), ((F(2, 3), F(2, 3)), 2, 2, (F(2, 3), F(0)))]

val = lambda d: 0 if d == Z else d
q_of = lambda t: t[0][0]
for T in (CULIK, KARI):       # every tile is a multiplication tile: q * n + w = s + e
    assert all(q * val(n) + w == val(s) + e for (q, w), n, s, (_, e) in T)
    assert all(t[0][0] == t[3][0] for t in T)
print('all tiles satisfy q*top + left = bottom + right')

def slabbe_set(T):
    """WangTileSet in slabbe's convention (E, N, W, S), colours as strings"""
    c = lambda x: '%s:%s' % x if isinstance(x, tuple) else str(x)
    return WangTileSet([(c(e), c(n), c(w), c(s)) for (w, n, s, e) in T])

U = slabbe_set(CULIK)
flipTB = [(w, s, n, e) for (w, n, s, e) in KARI]      # Kari 14 reflected in a horizontal line
Kf, K0 = slabbe_set(flipTB), slabbe_set(KARI)

# markers: none in the direction e1; in the direction e2 exactly the six x3 tiles
assert not U.find_markers(i=1, radius=1, solver="dancing_links")
assert not U.find_markers(i=1, radius=2, solver="dancing_links")
markers = U.find_markers(i=2, radius=1, solver="dancing_links")
assert markers == [[0, 1, 2, 3, 4, 5]] and all(q_of(CULIK[k]) == 3 for k in markers[0])
M = markers[0]
rest = WangTileSet([t for k, t in enumerate(U) if k not in M])
s = next(s for s in range(1, 13) if not rest.solver(s, s).has_solution(solver="dancing_links"))
print('markers in the direction e2: the x3 tiles %s (the x1/2 tiles alone do not tile a %sx%s square)' % (M, s, s))

# desubstitution, markers merged with the row above
V, omega = U.find_substitution(M, i=2, radius=1, side="left", solver="dancing_links")
print('desubstitution: %s -> %s tiles' % (len(U), len(V)))
print('omega =', omega)
images = [omega([[a]])[0] for a in range(len(V))]
dominoes = [col for col in images if len(col) == 2]
singles = [col for col in images if len(col) == 1]
assert len(dominoes) == 10 and len(singles) == 4
assert all(q_of(CULIK[b]) == 3 and q_of(CULIK[a]) == F(1, 2) for b, a in dominoes)   # x1/2 tile on top of a x3 tile
assert all(q_of(CULIK[a]) == F(1, 2) for (a,) in singles)
print('10 dominoes (x1/2 on top of x3: multiply by 3/2 downwards) and 4 single x1/2 tiles')

# a merged tile multiplies by 3/2: (3/2) * top + left = bottom + right, with the carries of the merged tile
for b, a in dominoes:                                  # b = x3 tile (bottom), a = x1/2 tile (top)
    (_, wa), na, sa, (_, ea) = CULIK[a]
    (_, wb), nb, sb, (_, eb) = CULIK[b]
    assert val(sa) == nb                               # they fit: the bottom of a is the top of b
    assert F(3, 2) * val(na) + (3 * wa + wb) == val(sb) + (3 * ea + eb)
print('each domino is a x3/2 multiplication tile with carry 3 * (x1/2 carry) + (x3 carry)')

# the 14 tiles are Kari 14 reflected in a horizontal line, and not Kari 14 itself
assert not V.is_equivalent(K0)
ok, vert, horiz, beta = V.is_equivalent(Kf, certificate=True)
assert ok
print('equivalent to Kari 14 reflected in a horizontal line (not to Kari 14 itself)')
print('  vertical-edge colours   :', vert)
print('  horizontal-edge colours :', horiz)
print('  tiles                   :', beta)

# omega maps every valid domino of V to a valid patch of Culik 13 (so tilings to tilings)
def valid(w, tiles):
    h = {(w[i][j], w[i+1][j]) for i in range(len(w) - 1) for j in range(len(w[0]))}
    v = {(w[i][j], w[i][j+1]) for i in range(len(w)) for j in range(len(w[0]) - 1)}
    return all(tiles[a][0] == tiles[b][2] for a, b in h) and all(tiles[a][1] == tiles[b][3] for a, b in v)
LV, LU = list(V), list(U)
H2 = [[[a], [b]] for a in range(len(V)) for b in range(len(V)) if valid([[a], [b]], LV)]
V2 = [[[a, b]] for a in range(len(V)) for b in range(len(V)) if valid([[a, b]], LV)]
assert all(len(omega([w[0]])[0]) == len(omega([w[1]])[0]) for w in H2)
assert all(valid(omega(w), LU) for w in H2 + V2)
print('omega maps the %s horizontal and %s vertical valid dominoes to valid patches of Culik 13' % (len(H2), len(V2)))

print('Culik 13 desubstitutes in one step to Kari 14 (reflected): every x2/3 row of Kari is a x1/2 row and a x3 row of Culik')
