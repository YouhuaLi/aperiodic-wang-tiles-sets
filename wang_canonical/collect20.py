"""Collect 20-tile records, checking D4 + colour equivalence without graph6.

Run with the repository's Python (python-sat, sympy), then pipe to graph20.py
under Sage. Internal order here is W,N,S,E. Output to Sage is E,N,W,S.
"""
import ast
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / d) for d in ('prover', 'stripes', 'kari2')]
from jr_variants import tree
from known import equivalent
from labbe_u19 import U19
from markers import relabel
from merge_prove import moves
from wangcore import prune


def read(name):
    return json.loads((ROOT / name).read_text())


def wnse(tiles):
    return [(w, n, s, e) for e, n, w, s in tiles]


def records():
    for k, tiles in read('stripes/jr_labbe_chain.json').items():
        if len(tiles) == 20:
            yield k, wnse(tiles)

    cf = [ast.literal_eval(line) for line in
          (ROOT / 'rotation/cf2_20_tiles.txt').read_text().splitlines()]
    yield 'cf2_20', cf
    # Reproduce the first two accepted merges in prover/mp20.log.
    for i, move in enumerate(('v 0<-3', 'v 1<-4'), 1):
        merged = dict(moves(cf))[move]
        cf = relabel(sorted(set(merged)))
        yield f'mp20[{i}]', cf

    for node in read('stripes/u19_up.json')['nodes']:
        if node['size'] == 20:
            tiles = [t.split('|') if '|' in t else t for t in node['tiles']]
            yield f"u19_up[{node['id']}]", wnse(tiles)
    for name, entry in read('jr_parents/starts.json').items():
        for field in ('Y', 'base'):
            if len(entry[field]) == 20:
                yield f'{name}.{field}', list(map(tuple, entry[field]))

    # Same parameters and zero-based traversal indices as compare_u19.py.
    for i, (tiles, path) in enumerate(tree(U19, 3, 40)):
        if len(tiles) == 20:
            yield f'U19[{i}]/' + '/'.join(path), tiles

    for k, tiles in read('jr_parents/labbe_sets.json').items():
        if len(tiles) == 20:
            yield 'labbe_sets.' + k, wnse(tiles)
    for k, entry in read('jr_parents/labbe_chain_subst.json').items():
        if isinstance(entry, dict) and len(entry['tiles']) == 20:
            yield 'labbe_chain_subst.' + k, wnse(entry['tiles'])


def counterexample():
    """Split the two JR loops on colour 2, reversing only this component in B."""
    jr = wnse([tuple(map(int, t)) for t in read('stripes/jr_labbe_chain.json')['T0']])
    assert jr[:2] == [(2, 4, 1, 2), (2, 2, 0, 2)]
    loops = [(c, c) for c in (2, 4, 5)]
    extra = [(w, 4, 1, e) for w, e in loops + [(4, 2), (5, 2)]]
    extra += [(w, 2, 0, e) for w, e in loops + [(2, 4), (4, 5), (5, 2)]]
    a = jr[2:] + extra
    b = jr[2:] + [(e, n, s, w) for w, n, s, e in extra]
    for tiles in (a, b):
        collapse = {4: 2, 5: 2}
        assert set(jr) <= set(tiles)
        assert {(collapse.get(w, w), n, s, collapse.get(e, e))
                for w, n, s, e in tiles} == set(jr)
    assert equivalent(a, b) is None
    return [('A', a), ('B', b)]


def classify(items):
    groups = {}
    result = []
    for name, tiles in items:
        assert len(tiles) == len(set(tiles)) == 20, name
        assert len(prune(relabel(tiles), 2)) == 20, name
        key = next((k for k, rep in groups.items() if equivalent(tiles, rep)), name)
        groups.setdefault(key, tiles)
        result.append((name, key, [(e, n, w, s) for w, n, s, e in tiles]))
    return result


if __name__ == '__main__':
    json.dump({'repo': classify(records()), 'example': classify(counterexample())}, sys.stdout)
