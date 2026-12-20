"""Two inequivalent 20-tile Wang sets with the same canonical graph6 string.

    sage -python demo_graph20.py
    sage -python demo_graph20.py /path/to/slabbe/wang_tiles.py

Source: https://gitlab.com/seblabbe/slabbe/-/blob/develop/slabbe/wang_tiles.py#L2322
"""
import runpy
import sys
from collections import Counter

from sage.all import Graph


# Each four-digit word lists east, north, west, south, as in the PDF.
common = "1131 1232 3133 0131 0001 3102 0212 1214 3312 2421 2220 4441 5451 4240 5250"
A = [tuple(map(int, t)) for t in (common + " 2441 2451 4220 5240 2250").split()]
B = [tuple(map(int, t)) for t in (common + " 4421 5421 2240 4250 5220").split()]


def offline_graph(tiles):
    """Same incidence and opposite-color edges for Sage without slabbe.to_graph."""
    edges = [(('tile', i), (side, c)) for i, tile in enumerate(tiles)
             for side, c in zip('ENWS', tile)]
    for i, j in [(0, 2), (1, 3)]:
        for c in {t[k] for t in tiles for k in (i, j)}:
            edges.append((('ENWS'[i], c), ('ENWS'[j], c)))
    return Graph(edges)


def main():
    if len(sys.argv) > 1:
        WangTileSet = runpy.run_path(sys.argv[1])['WangTileSet']
    else:
        try:
            from slabbe import WangTileSet
        except ModuleNotFoundError:
            WangTileSet = None

    assert len(set(A)) == len(set(B)) == 20
    # No symmetry or bijective color renaming can change side multiplicities.
    east = sorted(Counter(t[0] for t in A).values())
    sides = [sorted(Counter(side).values()) for side in zip(*B)]
    print("A east color counts:", east)
    print("B color counts (E, N, W, S):", sides)
    print("Any side of B matches A's east counts:", east in sides)
    assert east not in sides, "Side counts do not rule out equivalence"
    print("The tile sets are inequivalent under D4 and color renaming.")

    if len(sys.argv) > 1 or hasattr(WangTileSet, 'to_graph'):
        print("Using WangTileSet.to_graph() from", sys.argv[1] if len(sys.argv) > 1 else "slabbe")
        ga = WangTileSet(A).to_graph()
        gb = WangTileSet(B).to_graph()
        assert ga == offline_graph(A) and gb == offline_graph(B)
    else:
        print("Using the offline Sage implementation of to_graph()")
        ga, gb = offline_graph(A), offline_graph(B)

    print(f"A: {ga}, {ga.size()} edges")
    print(f"B: {gb}, {gb.size()} edges")
    print("Equal with original vertex labels:", ga == gb)
    print("Isomorphic:", ga.is_isomorphic(gb))

    # An explicit isomorphism fixes every tile index and swaps just three pairs.
    swap = {('E', c): ('W', c) for c in (2, 4, 5)}
    swap.update({('W', c): ('E', c) for c in (2, 4, 5)})
    assert ga.relabel(swap, inplace=False) == gb

    # Pin the canonical labeling algorithm to reproduce the PDF even with Bliss.
    ca = ga.canonical_label(algorithm='sage')
    cb = gb.canonical_label(algorithm='sage')
    print("A graph6:", ca.graph6_string())
    print("B graph6:", cb.graph6_string())
    print("Same canonical graph:", ca == cb)
    print("Same graph6 string:", ca.graph6_string() == cb.graph6_string())
    assert ca == cb and ca.graph6_string() == cb.graph6_string()


if __name__ == '__main__':
    main()
