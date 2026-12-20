# Small aperiodic Wang tile sets

SageMath scripts that verify aperiodicity (or self-similarity) of small sets
of Wang tiles (11 to 14 tiles, and a 24-tile set for the silver ratio) by marker desubstitution (Labbé's
FindMarkers / FindSubstitution). Each script states the claim and the
argument in its docstring and checks every step with assertions.

Requirements: [SageMath](https://www.sagemath.org/) with Labbé's
[slabbe](https://pypi.org/project/slabbe/) package
(`sage -pip install slabbe`). Run a script with `sage <file>.sage`.

| Directory | Script | What it verifies |
|---|---|---|
| `11/` | `jr_labbe_chain.sage` | Labbé's chain T0 = JR11 → T1 → … → T12 = U for the Jeandel–Rao set (arXiv:1808.07768); writes `jr_labbe_chain.json` |
| `12/` | `jr_desub12.sage` | JR desub 12: one desubstitution step to JR11 |
| | `12a.sage`, `12b.sage` | 12a, 12b: three desubstitutions lead to Labbé's T3, so they are rewritings of JR11 |
| `13/` | `13a.sage`, `13b.sage` | 13a, 13b: three desubstitutions lead to the self-similar 14b |
| | `13c.sage` | 13c: two desubstitutions lead to the self-similar 14a (rotated) |
| | `culik_to_kari.sage` | Culik's 13 tiles desubstitute in one step to Kari's 14 tiles (reflected) |
| `14/` | `14a.sage`, `14b.sage` | 14a and 14b are self-similar (Fibonacci-sized blocks, area growth φ⁴) |
| | `14a_tree.sage`, `14a_closure.sage` | the desubstitution tree and closure of 14a; `14a_closure.json` |
| `24/` | `silver24.sage` | a 24-tile set: four desubstitutions lead to Labbé's 25 metallic mean tiles T2 for the silver ratio (arXiv:2312.03652), so it is aperiodic |
| `paper/` | `culik_kari.tex` | draft note: Culik 13 is one desubstitution of Kari 14 (reflected); build with `make` (pdflatex + sagetex) |

Graphical demos of these sets (tiles, desubstitution chains, patches) are at
https://dalaoli.dev/en/wang-tiles/.
