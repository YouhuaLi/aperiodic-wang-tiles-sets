# 在 Sage 中运行 load("wang_tiles_to_graph.sage") 即可使用。
# 在本目录执行 sage -python -m sage.doctest wang_tiles_to_graph.sage 可运行下列例子。

from itertools import combinations
from sage.all import Graph
from slabbe import WangTileSet


def wang_tiles_to_graph(tiles):
    """
    将 slabbe 的 WangTileSet 转换为具有 4n + 4 个顶点的无向简单图。

    tiles 可直接传入 WangTileSet，也可以传入砖的列表。
    每块砖按 (E, N, W, S) 即右、上、左、下给出，颜色必须可哈希。
    重复砖只计一次。四个方向点构成辅助环，每块砖也有独立的四环。
    顶点 (i, d) 表示第 i 块砖的 d 边，与方向点 d 相连。
    同轴同色的砖顶点两两相连，E/W 和 N/S 分别使用独立的颜色表。

    整体旋转或翻转、每轴分别改色、重排砖的顺序都保持图同构。
    砖集包含（允许上述变换和单射改色）等价于诱导子图包含。

    EXAMPLES:

    用字符串颜色构造 WangTileSet，然后直接传入函数::

        sage: load("wang_tiles_to_graph.sage")
        sage: from slabbe import WangTileSet
        sage: K_tiles = [(0, 0, 0, 0), (1, 0, 1, 0)]
        sage: K = WangTileSet([tuple(map(str, t)) for t in K_tiles])
        sage: G = wang_tiles_to_graph(K)
        sage: G.order(), G.size()
        (12, 28)
        sage: G == wang_tiles_to_graph(K_tiles)
        True

    原来的两砖反例仍然可以区分::

        sage: B = WangTileSet([("0", "0", "1", "0"), ("1", "0", "0", "0")])
        sage: G.is_isomorphic(wang_tiles_to_graph(B))
        False

    顺时针旋转 90 度后，只需各做一次规范标号即可比较::

        sage: R = wang_tiles_to_graph(K.rotate())
        sage: G.canonical_label() == R.canonical_label()
        True

    加入一块砖，原图仍为诱导子图::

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
