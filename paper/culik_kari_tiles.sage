r"""
Culik's 13 and Kari's 14 Wang tiles as data, shared by the paper
(loaded silently by sagetex) and by make_figure.sage.

A tile is (left carry, top digit, bottom digit, right carry), a carry is
(q, c) where q is the multiplier of the row.  Same data as
../13/culik_to_kari.sage.
"""
from slabbe import WangTileSet

F = lambda a, b=1: QQ(a) / QQ(b)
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

def wang_tile_set(T):
    """WangTileSet in slabbe's convention (E, N, W, S), colours as strings"""
    c = lambda x: '%s:%s' % x if isinstance(x, tuple) else str(x)
    return WangTileSet([(c(e), c(n), c(w), c(s)) for (w, n, s, e) in T])

def reflect(T):
    """reflection in a horizontal line: exchange top and bottom"""
    return [(w, s, n, e) for (w, n, s, e) in T]

U = wang_tile_set(CULIK)                    # Culik 13
K = wang_tile_set(KARI)                     # Kari 14
K_reflected = wang_tile_set(reflect(KARI))  # Kari 14 reflected
