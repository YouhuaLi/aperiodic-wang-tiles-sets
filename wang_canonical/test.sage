# Run sage test.sage sets.txt [--output-img [filename]]
# Each line contains one tile set, e.g. abcd adce 3933. Skip blank lines and lines starting with #.
import argparse
import math
from pathlib import Path

load(str(Path(__file__).resolve().with_name("wang_tiles_to_graph.sage")))

INK = "#172e49"
MUTED = "#526981"
SPOKE = "#9bafc6"
EW = "#007e79"
NS = "#ce541b"
SIDES = "ENWS"


def read_sets(filename):
    records = []
    with filename.open(encoding="utf-8-sig") as stream:
        for line_no, line in enumerate(stream, 1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            words = line.split()
            for word in words:
                if len(word) != 4:
                    raise ValueError(f"{filename}:{line_no}: tile {word!r} must have exactly four characters in ENWS order")
            # Preserve first occurrence order so tile indices match the labels in the plot.
            tiles = list(dict.fromkeys(words))
            graph = wang_tiles_to_graph(WangTileSet([tuple(t) for t in tiles]))
            records.append((line_no, tiles, graph))
    if not records:
        raise ValueError(f"No tile sets found in {filename}")
    return records


def layout(count, radius):
    # Place tiles clockwise without rotating them. Offset the layout slightly to reduce overlap.
    spacing = 0.69r * math.sin(math.pi / max(2, count))
    ring = min(radius * 0.31r, radius * spacing / (1 + spacing))
    hub = radius * 0.20r
    offset = radius - ring
    step = math.tau / count
    pos = {}
    unit = [(1, 0), (0, 1), (-1, 0), (0, -1)]
    for d, (dx, dy) in zip(SIDES, unit):
        pos[d] = (hub * dx, hub * dy)
    for i in range(count):
        angle = (0.38r if count <= 2 else math.pi / 2 - 0.13r) - i * step
        x, y = offset * math.cos(angle), offset * math.sin(angle)
        for d, (dx, dy) in zip(SIDES, unit):
            pos[i, d] = (x + ring * dx, y + ring * dy)
    if count == 1:
        # For one tile, use concentric 4-cycles so the four direction edges do not cross.
        for d, (dx, dy) in zip(SIDES, unit):
            pos[d] = (radius * dx, radius * dy)
            pos[0, d] = (radius * 0.46r * dx, radius * 0.46r * dy)
    return pos, ring


def route(a, b, bend, positions, clearance, limit):
    import numpy as np

    # Sample candidate curves and favor gentle bends that avoid other vertices and stay in bounds.
    start, end = complex(*a), complex(*b)
    bends = np.array([bend, -bend, 0.28, -0.28, 0.46, -0.46, 0.68, -0.68], dtype=float)
    controls = (start + end) * 0.5r - complex(0, 1) * bends * (end - start)
    t = np.linspace(0, 1, 41)[1:-1]
    points = start*(1.0r-t)**2r + 2.0r*t*(1.0r-t)*controls[:, None] + end*t**2r
    obstacles = positions[(positions != start) & (positions != end)]
    distances = np.abs(points[:, :, None] - obstacles).min(axis=(1, 2))
    outside = np.maximum(np.abs(points.real), np.abs(points.imag)).max(axis=1) > limit
    costs = np.maximum(0.0r, clearance - distances) + 100.0r*outside
    p = controls[np.argmin(costs)]
    return p.real, p.imag


def draw_graph(ax, tiles, graph, radius):
    import numpy as np
    from matplotlib.patches import PathPatch
    from matplotlib.path import Path as DrawPath

    n = len(tiles)
    pos, ring = layout(n, radius)
    node = min(10, ring * 0.32r)
    width = min(1.6r, node / 5.0r)
    positions = np.array([complex(*p) for p in pos.values()])
    opacity = max(0.10r, min(1.0r, 4.5r/n, 44.0r * n / graph.size()))
    # Use vertex names to classify each graph edge by cycle, direction, or color match.
    for u, v in graph.edge_iterator(labels=False):
        a, b = pos[u], pos[v]
        bend = 0.0r
        if isinstance(u, str) != isinstance(v, str):
            if isinstance(v, str):
                a, b = b, a
            color, lw, z = SPOKE, width * 0.72r, 1
            bend = 0.12r if n > 1 else 0.0r
        elif isinstance(u, str) or (u[1] in "EW") != (v[1] in "EW"):
            color, lw, z = INK, width * 1.30r, 3
        else:
            color = EW if u[1] in "EW" else NS
            lw, z = width, 2
            if u[0] != v[0]:
                # Bend edges between tiles outward to avoid the central direction cycle.
                bend = 0.30r if a[0]*b[1] > a[1]*b[0] else -0.30r
        if bend and n <= 24:
            mid = route(a, b, bend, positions, node + 3, radius + 12)
        else:
            mid = ((a[0]+b[0])/2 + bend*(b[1]-a[1]),
                   (a[1]+b[1])/2 - bend*(b[0]-a[0]))
        path = DrawPath([a, mid, b], [DrawPath.MOVETO, DrawPath.CURVE3, DrawPath.CURVE3])
        alpha = 1.0r if z == 3 else opacity
        ax.add_patch(PathPatch(path, fill=False, color=color, lw=lw, alpha=alpha, zorder=z))
    for v, (x, y) in pos.items():
        hub = isinstance(v, str)
        d = v if hub else v[1]
        label = d if hub else tiles[v[0]][SIDES.index(d)]
        color = INK if hub else (EW if d in "EW" else NS)
        r = 10 if hub else node
        ax.scatter([x], [y], s=(2*r)**2, facecolor=color if hub else "white",
                   edgecolor=color, linewidth=width, zorder=4)
        if r >= 3:
            ax.text(x, y, label, ha="center", va="center", fontsize=r, weight="bold",
                    color="white" if hub else color, zorder=5, parse_math=False)
    lim = radius + 18
    ax.set(xlim=(-lim, lim), ylim=(-lim, lim))
    ax.set_axis_off()


def render(records, output):
    from matplotlib.backends.backend_agg import FigureCanvasAgg
    from matplotlib.figure import Figure
    from matplotlib.patches import FancyBboxPatch
    from matplotlib.transforms import Affine2D

    count = len(records)
    cols = math.ceil(math.sqrt(count))
    rows = math.ceil(count / float(cols))
    largest = max(len(t) for _, t, _ in records)
    side = min(840, max(340, 36 * largest))
    per_line = int((side - 32) // 30)
    lines = math.ceil(largest / float(per_line))
    card = side + 55 + 13 * lines
    gap = 14
    width, height = cols * (side + gap) + gap, rows * (card + gap) + 70
    fig = Figure(figsize=(width / 72.0r, height / 72.0r), facecolor="#eff3f8")
    FigureCanvasAgg(fig)
    # Use points for labels and panels to keep font sizes consistent across tile sets.
    def text(x, y, value, size, color=INK, **kw):
        fig.text(float(x)/width, 1-float(y)/height, value, fontsize=size, color=color,
                 va="center", parse_math=False, **kw)
    text(gap, 20, "Wang tile graphs", 17, weight="bold")
    text(width-gap, 20, "E  N  W  S", 10, MUTED, ha="right", weight="bold")
    for x, label, color in [(0, "Rings", INK), (72, "Direction", SPOKE),
                            (160, "E/W match", EW), (253, "N/S match", NS)]:
        text(gap+x, 46, "━", 13, color, weight="bold")
        text(gap+x+17, 46, label, 9, MUTED)
    for i, (line_no, tiles, graph) in enumerate(records):
        row, col = divmod(i, cols)
        used = min(cols, count - row*cols)
        x = gap + (col + (cols-used)*0.5r) * (side+gap)
        y = 70 + row * (card+gap)
        box = FancyBboxPatch((x, height-y-card), side, card, boxstyle="round,pad=0,rounding_size=9",
                             transform=Affine2D().scale(1/72.0r) + fig.dpi_scale_trans,
                             facecolor="white", edgecolor="none", zorder=-1)
        fig.add_artist(box)
        text(x+16, y+20, f"Set {i+1:02d}", 13, weight="bold")
        text(x+75, y+20, f"line {line_no}", 9, MUTED)
        tiles_label = "1 tile" if len(tiles) == 1 else f"{len(tiles)} tiles"
        stats = f"{tiles_label}   ·   {graph.order()} vertices   ·   {graph.size()} edges"
        text(x+side-16, y+20, stats, 9, MUTED, ha="right")
        for j in range(0, len(tiles), per_line):
            text(x+16, y+42+13*(j//per_line), " ".join(tiles[j:j+per_line]),
                 9.5r, INK, family="DejaVu Sans Mono")
        ax = fig.add_axes([float(x)/width, float(height-y-card+6)/height,
                           float(side)/width, float(side)/height])
        draw_graph(ax, tiles, graph, side//2 - 18)
    # Lower the resolution for large batches to limit canvas memory use.
    dpi = min(180, 72 * math.sqrt(64000000.0r / (width * height)))
    fig.savefig(output, dpi=float(dpi))


def main():
    parser = argparse.ArgumentParser(
        prog="sage test.sage",
        description="Print the canonical graph6 string for each Wang tile set and optionally plot all graphs in one image.",
    )
    parser.add_argument("input", type=Path,
                        help="UTF-8 file with one tile set per line. Separate tiles with spaces and use four characters per tile in ENWS order.")
    parser.add_argument("--output-img", type=Path, nargs="?", const=Path("result.png"),
                        metavar="FILE", help="Save all graphs in one image. If FILE is omitted, write result.png in the current directory.")
    args = parser.parse_args()
    output = args.output_img
    if output is not None and output.resolve() == args.input.resolve():
        parser.error("The output image and input file must have different paths")
    try:
        records = read_sets(args.input)
        for i, (line_no, _, graph) in enumerate(records, 1):
            code = graph.canonical_label(algorithm="sage").graph6_string()
            print(f"Set {i:02d} (line {line_no})  {code}", flush=True)
        if output is not None:
            render(records, output)
            print(f"Saved {len(records)} graph{'s' if len(records) != 1 else ''} to {output}")
    except (OSError, ValueError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
