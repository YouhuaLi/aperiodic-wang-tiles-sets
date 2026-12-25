# Run load("wang_tiles_to_graph.sage") in Sage to load the function.
# To run the examples, use the following command from this directory:
# sage -python -m sage.doctest wang_tiles_to_graph.sage

from itertools import combinations
from sage.all import Graph
from slabbe import WangTileSet


def wang_tiles_to_graph(tiles):
    """
    Convert a set of n distinct Wang tiles to a simple undirected graph
    with 4n + 4 vertices.

    The tiles argument accepts a WangTileSet from slabbe or a list of tiles.
    Each tile gives four hashable colours in (E, N, W, S) order (right,
    top, left, bottom). Duplicate tiles count only once.

    The four direction vertices form an auxiliary cycle, and each tile
    has its own 4-cycle. Vertex (i, d) represents side d of tile i and
    connects to direction vertex d. All side vertices with the same colour
    on the same axis form a clique. The E/W and N/S axes use separate
    colour palettes.

    Rotating or reflecting the entire tile set, renaming colours independently
    on each axis, and reordering the tiles preserve the graph up to isomorphism.
    Tile set inclusion up to these transformations and injective colour
    mappings is equivalent to induced subgraph containment.

    EXAMPLES:

    Create a WangTileSet with string colours and pass it directly to the function::

        sage: load("wang_tiles_to_graph.sage")
        sage: from slabbe import WangTileSet
        sage: K_tiles = [(0, 0, 0, 0), (1, 0, 1, 0)]
        sage: K = WangTileSet([tuple(map(str, t)) for t in K_tiles])
        sage: G = wang_tiles_to_graph(K)
        sage: G.order(), G.size()
        (12, 28)
        sage: G == wang_tiles_to_graph(K_tiles)
        True

    The graphs in the original two-tile counterexample remain distinguishable::

        sage: B = WangTileSet([("0", "0", "1", "0"), ("1", "0", "0", "0")])
        sage: G.is_isomorphic(wang_tiles_to_graph(B))
        False

    After a 90-degree clockwise rotation, compare the graphs by computing
    a canonical labelling for each graph once::

        sage: R = wang_tiles_to_graph(K.rotate())
        sage: G.canonical_label() == R.canonical_label()
        True

    Adding a tile preserves the original graph as an induced subgraph::

        sage: small = wang_tiles_to_graph(K)
        sage: large = wang_tiles_to_graph(WangTileSet(K.tiles() + [("1", "1", "0", "0")]))
        sage: large.subgraph_search(small, induced=True) is not None
        True
    """
    if isinstance(tiles, WangTileSet):
        tiles = tiles.tiles()

    directions = "ENWS"
    graph = Graph()
    graph.add_cycle(list(directions))
    groups = {}

    for i, tile in enumerate(dict.fromkeys(map(tuple, tiles))):
        if len(tile) != 4:
            raise ValueError("每块砖须按 (E, N, W, S) 给出四个颜色")
        graph.add_cycle([(i, d) for d in directions])
        for d, colour in zip(directions, tile):
            graph.add_edge(d, (i, d))
            axis = "EW" if d in "EW" else "NS"
            groups.setdefault((axis, colour), []).append((i, d))

    for group in groups.values():
        graph.add_edges(combinations(group, 2))
    return graph
