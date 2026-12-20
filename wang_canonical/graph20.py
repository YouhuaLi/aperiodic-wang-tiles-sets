"""sage -python graph20.py [path/to/develop/slabbe/wang_tiles.py] < records.json

Input from collect20.py. Print one TSV row per D4 + colour class.
"""
import json
import runpy
import sys
from collections import defaultdict
from pathlib import Path

from sage.all import Graph

canonical = runpy.run_path(str(Path(__file__).with_name('canonical.sage')),
                           init_globals={'Graph': Graph})


def to_graph(tiles):
    """Offline equivalent of slabbe WangTileSet.to_graph for (E,N,W,S)."""
    edges = [(('tile', i), (side, c)) for i, t in enumerate(tiles)
             for side, c in zip('ENWS', t)]
    for i, j in ((0, 2), (1, 3)):
        colours = {t[k] for t in tiles for k in (i, j)}
        edges.extend((('ENWS'[i], c), ('ENWS'[j], c)) for c in colours)
    return Graph(edges)


def code(graph):
    # Sage installations with Bliss may choose a different canonical numbering.
    return graph.canonical_label(algorithm='sage').graph6_string()


def check(records, upstream):
    groups = defaultdict(list)
    by_code = defaultdict(set)
    forms = {}
    results = {}
    for name, key, raw in records:
        tiles = list(map(tuple, raw))
        graph = to_graph(tiles)
        if upstream:
            original = upstream(tiles).to_graph()
            assert graph == original, name
            graph = original
        g6 = code(graph)
        for image in canonical['dihedral_images'](tiles):
            assert code(to_graph(image)) == g6, name
        form = canonical['canonical_form'](tiles)
        assert forms.setdefault(form, key) == key, name
        result = graph.order(), graph.size(), g6
        assert results.setdefault(key, result) == result, name
        groups[key].append(name)
        by_code[g6].add(key)
    assert len(forms) == len(groups)
    collisions = [sorted(keys) for keys in by_code.values() if len(keys) > 1]
    print(f'{len(records)} records, {len(groups)} classes, {len(by_code)} graph6, '
          f'collisions {collisions}', file=sys.stderr)
    return [(key, *results[key], names) for key, names in groups.items()]


def main():
    upstream = runpy.run_path(sys.argv[1])['WangTileSet'] if len(sys.argv) > 1 else None
    sample = [(1,6,1,8), (2,6,1,7), (3,7,1,6), (1,6,2,6),
              (2,8,2,7), (2,7,3,6), (3,6,3,7)]
    graph = upstream(sample).to_graph() if upstream else to_graph(sample)
    assert code(graph) == 'R_??G??@_aCcGiGS@G_p?Q?YOG?B_g'
    data = json.load(sys.stdin)
    print('source', 'class', 'vertices', 'edges', 'graph6', 'other_records', sep='\t')
    for source, records in data.items():
        rows = check(records, upstream)
        if source == 'example':
            assert len(rows) == 2 and rows[0][3] == rows[1][3]
        for key, n, m, g6, names in rows:
            print(source, key, n, m, g6, ', '.join(names[1:]) or '-', sep='\t')


if __name__ == '__main__':
    main()
