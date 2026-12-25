# Wang tile sets as graphs

[`wang_tiles_to_graph.sage`](wang_tiles_to_graph.sage) encodes a finite set of
Wang tiles as one simple undirected graph. Each tile contributes a 4-cycle.
One extra 4-cycle gives all tiles a common frame of reference.

The encoding turns two questions about tile sets into ordinary graph problems.

| Question | Graph test |
| --- | --- |
| Are two sets equivalent up to a global rotation or reflection and color renaming? | Graph isomorphism |
| Can one set be obtained by selecting tiles from the other, up to the same symmetries? | Induced subgraph isomorphism |

Both tests ignore vertex names. Neither requires constructing eight rotated
and reflected copies of the input.

## Quick start

Run the examples from this directory in SageMath with `slabbe` installed.

```python
load("wang_tiles_to_graph.sage")
from slabbe import WangTileSet

A = WangTileSet([tuple("0000"), tuple("1010")])
G = wang_tiles_to_graph(A)
assert (G.order(), G.size()) == (12, 28)
assert G.is_isomorphic(wang_tiles_to_graph(A.rotate()))

B = wang_tiles_to_graph(["0010", "1000"])
assert not G.is_isomorphic(B)
```

The two sets use the same colors equally often on every side. In the first
set, each tile can sit next to a copy of itself horizontally. In the second,
the two tiles must alternate within each row. The graph preserves this distinction.
See **Set 02** and **Set 03** in the [example image](result.png).

## Construction

Write each tile in **ENWS** order, starting on the right and going
counterclockwise. For example, `abcd` has the following sides.

```text
             N = b
               ●
             /   \
    W = c  ●       ●  E = a
             \   /
               ●
             S = d
```

The function accepts a `WangTileSet` or an iterable of four-tuples of
hashable colors. A four-character string is a convenient shorthand.
Duplicate tiles count once. E and W share one color alphabet, and N and S
share another. The same symbol on different axes creates no color constraint.

For a set $T$ of $n$ distinct tiles, build $G(T)$ in four steps.

1. **Direction cycle.** Add four vertices and join them in the cycle
   `E — N — W — S — E`.
2. **Tile cycles.** For each tile $i$, add four new vertices
   `(i, E)`, `(i, N)`, `(i, W)`, `(i, S)` and join them in the same cyclic order.
3. **Direction edges.** Join each tile vertex `(i, d)` to direction vertex `d`.
4. **Color edges.** On each axis, join every pair of distinct tile vertices
   of the same color. Each color class on that axis forms a clique.

Step 4 includes equal colors on the same side of different tiles, as well
as equal colors on opposite sides of a single tile. An edge from `(i, E)`
to `(j, W)` means that tile $j$ can sit to the right of tile $i$. An edge
from `(i, N)` to `(j, S)` means that $j$ can sit above $i$.

If $m_{a,c}$ counts occurrences of color $c$ on axis $a$, the graph has

$$
|V| = 4n + 4, \qquad
|E| = 8n + 4 + \sum_{a,c} \binom{m_{a,c}}{2}.
$$

The empty set gives just the direction cycle. Color edges can add chords
and extra 4-cycles. Counting all 4-cycles therefore overcounts the tiles.

To read the tiles back once the direction cycle is identified, choose a
starting vertex and a traversal order for E, N, W, S. Each remaining vertex
has exactly one neighbor on that cycle, which determines its direction.
Keeping only edges between the two axes gives the disjoint tile cycles.
Looking within each axis instead gives one connected component per color.

## Equivalence and canonical strings

Two tile sets are equivalent if a single symmetry of the square
($D_4$) applied to every tile, followed by a consistent bijective renaming
of the colors on each axis, takes one set to the other. A quarter turn
exchanges the axes. Tile order is immaterial.

**Two tile sets are equivalent if and only if their graphs are isomorphic.**
The direction cycle has exactly the eight symmetries of a square. Its edges
to the tiles force the same choice of directions throughout the set.
The converse, including how to recognize the direction cycle in an
unlabeled graph, follows from the containment result below.

For a string suitable for equality tests or deduplication, apply canonical
labeling once before serializing the graph.

```python
def code(tiles):
    graph = wang_tiles_to_graph(tiles)
    return graph.canonical_label(algorithm="sage").graph6_string()

assert code(["0000", "1010"]) == code(["0707", "0303"])
assert code(["0000", "1010"]) != code(["0010", "1000"])
```

Use the same canonical labeling implementation when comparing stored
strings. Calling `graph6_string()` directly can give different strings for
different numberings of the same graph.

## Containment as an induced subgraph

Write $A \preceq B$ if one global square symmetry and an **injective**
color renaming on each axis send the tiles of $A$ into $B$. The larger set
may have extra colors. Distinct colors on an axis must remain distinct.

$$
A \preceq B
\quad\Longleftrightarrow\quad
G(A) \text{ is isomorphic to an induced subgraph of } G(B).
$$

```python
small = wang_tiles_to_graph(["0011", "0022"])
large = wang_tiles_to_graph(["0011", "0022", "1100"])
assert large.subgraph_search(small, induced=True) is not None
```

For the forward direction, keep the four direction vertices and all four
vertices of each selected tile. Every edge depends only on its endpoints,
so deleting other tiles leaves exactly the required graph. This is why
same-side color edges are kept even when that color also occurs on the
opposite side.

The **induced** condition preserves color inequalities. For example, deleting
both diagonals of the tile cycle in the graph of `0000` gives the graph of
`0011`. A plain subgraph test would accept these inequivalent single-tile
sets. An induced subgraph test rejects them.

<details>
<summary>Why the reverse implication holds without marking the direction cycle</summary>

Let $m=|A|>0$. In an induced embedding, let $K$ be the image of the
direction cycle of $A$ and let $H$ be the direction cycle of $B$. For each
$x$ on the chordless cycle $K$, let $P_x$ consist of vertices outside $K$
whose only neighbor on $K$ is $x$. For every edge $xy$ of $K$, there must
be a matching of size $m$ between $P_x$ and $P_y$, one edge per source tile.

Two facts about tile vertices suffice. On the same axis, adjacency means
equal colors. On different axes, adjacency means membership in the same tile.

**If $K=H$**, the map on directions is a square symmetry. Each source tile
maps to one whole target tile because consecutive sides lie on different
axes and are adjacent. Edges and nonedges within each axis recover exactly
the equalities and inequalities of colors. This gives the required injection.

**If $K$ uses some but not all direction vertices**, it contains an edge
such as $D_E E_i$, where $D_E$ denotes the east direction vertex.
The only edges between the exclusive neighbors of these endpoints are
$D_N N_i$ and $D_S S_i$. One closes $K$, leaving at most one for the
matching. Thus $m=1$. If $K$ uses $D_N N_i$, the source tile must use
$D_S,S_i$ and, by the same argument on $D_N N_i$, also $D_W,W_i$.
Both opposite pairs are nonadjacent. Tile $i$ also has unequal colors on
both pairs of opposite sides, since $S_i,W_i$ each have only one neighbor
on $K$. It realizes the source tile.

**If $K$ consists of tile vertices and uses a same-axis edge**, two such
edges cannot be consecutive because equal colors form a clique. The number
of axis changes is even, so the cyclic order must be
$x_i,y_i,y_j,x_j$, with $x$ horizontal, $y$ vertical, and $i\ne j$.
Write $\bar y_i$ for the other vertical side of tile $i$. The only possible
members of $P_{x_i}$ are its direction vertex and $\bar y_i$, since a
same-color neighbor also sees $x_j$. The only possible matching edge to
$P_{x_j}$ is $\bar y_i\bar y_j$. Hence $m=1$. Applying the same argument
to the other axis forces the remaining two sides $\bar x_i,\bar x_j$.
Again both opposite pairs are nonadjacent, and tile $i$ realizes the source
tile.

**Otherwise $K$ is the cycle of a target tile $t$.** Its opposite sides
have different colors on both axes. Align the source directions with this
cycle. Each $P_{d_t}$ contains $D_d$ and the other tiles' vertices of the
same axis and color as $d_t$. Between consecutive groups, direction vertices
can only match direction vertices, and tile vertices can only match sides
of the same tile. Thus a source tile maps either to $H$ or to a whole
other tile $u$. At most one source tile can map to another tile, since all
such source tiles would agree in every color. Hence $m\le 2$.

For $m=1$, the source tile is equivalent to $t$. For $m=2$, rename the
colors of the source tile mapped to $H$ to those of $t$ in order. On
each axis, the other source tile maps to the two sides of $u$ either in
order or swapped. Adjacency to $H$ tells which of the two colors it shares
with the first source tile. In the swapped case the colors of $u$ are
also swapped relative to $t$, so the same renaming gives $u$ in both cases.

This covers every chordless 4-cycle. In particular, for $m\ge 3$ every
induced embedding preserves the direction cycle. The empty set embeds
using $H$ alone. Equal-size containment gives the isomorphism result.

</details>

## Periodic tilings

The graph records local matches. To test a fixed horizontal period $k$,
form a directed graph with one edge for each legal row of $k$ tiles whose
last east color matches its first west color. The edge goes from the row's
word of south colors to its word of north colors.

A directed cycle of length $h$ stacks these rows into a $k \times h$
rectangle with matching opposite boundaries. Conversely, any such periodic
rectangle gives a closed walk. This tests width $k$ without bounding the
height. Checking finitely many widths alone cannot establish aperiodicity.

## Batch input and plotting

[`test.sage`](test.sage) reads one set per line. Separate tiles with
whitespace and use one character per color in ENWS order. Blank lines and
lines starting with `#` are ignored. For multi-character colors, use
four-tuples in the Sage API or rename each color consistently.

```text
# Two different tile sets
0000 1010
0010 1000
```

Run these commands from `wang_canonical/`.

```sh
sage test.sage sets.txt
sage test.sage sets.txt --output-img
sage test.sage example_sets.txt --output-img examples.png
```

Each run prints the set number, input line number, and canonical graph6
string. The first command writes no image. The second writes `result.png`
in the working directory. The third draws all sets in
[`example_sets.txt`](example_sets.txt) together. Plotting uses Matplotlib
and NumPy. The drawing colors distinguish edge types for the reader only.
