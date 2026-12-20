# 20 块 Wang 砖的 graph6 编码

[完整编码表](graph20.tsv)中，`repo` 是仓库样本，`example` 是另造的反例。每行代表一个等价类，`graph6` 列是可直接复制的完整字符串，`other_records` 列列出同类的其他记录。

**在本次样本上，27 个等价类得到 27 个不同的编码。一般情况下，即使限定为恰好 20 块的非周期集合，这个映射也不是单射。**

## 样本和判定标准

共 39 条记录。只忽略砖的排列顺序，按原始颜色标签和方向比较，得到 32 个集合。再允许全局的 8 种正方形对称、东西边与南北边分别双射改色，得到 27 类。等价关系由 [known.equivalent](../prover/known.py) 判定，并用 [canonical.sage](canonical.sage) 的带分区图独立复核。每条记录都恰有 20 种砖，经过仓库的半径 2 剪枝后仍保留 20 种。

| 来源 | 记录数 | 表中标识 |
|---|---:|---|
| [Labbé 链](../stripes/jr_labbe_chain.json) | 3 | T2、T7、T8 |
| [连分数构造](../rotation/cf2_20_tiles.txt)及[前两次合并](../rotation/FINDINGS.md) | 3 | cf2_20、mp20[1]、mp20[2] |
| [U19 上游节点](../stripes/u19_up.json) | 5 | u19_up[节点编号] |
| [去替换起点](../jr_parents/starts.json) | 6 | 4 个 Y 和 2 个 base |
| [U19 去替换树](../stripes/compare_u19.py) | 18 | U19[从 0 开始的遍历序号]/路径，用 `tree(U19, 3, 40)` 重建 |
| [Labbé 集合副本](../jr_parents/labbe_sets.json)及[替换数据](../jr_parents/labbe_chain_subst.json) | 4 | labbe_sets.*、labbe_chain_subst.T2 |

其中[仓库汇总表](../../wang_tiles_set_table.md)直接列名的 T₇ 和 cf2_20 分别得到 54 个顶点、97 条边和 50 个顶点、95 条边。样本不含未经确认的搜索候选。这里的 T₂ 指 Jeandel–Rao 链的第 2 步。

## 为什么会发生碰撞

[slabbe 的 to_graph](https://gitlab.com/seblabbe/slabbe/-/blob/develop/slabbe/wang_tiles.py?ref_type=heads#L2322) 给每种砖一个顶点，连接到该砖四个方向的颜色顶点。相同颜色的东西顶点之间、南北顶点之间也各连一条边。规范化时图没有指定顶点分区，因此有时**只在一部分颜色上互换东西**就能得到图同构。砖集等价要求对所有砖施加同一个几何变换。

### 两个非周期的 20 块集合 A、B

取 [Jeandel–Rao 论文图 3 的 T](https://arxiv.org/pdf/1506.06492#page=12)，即链中的 T0。以下四元组使用 (E,N,W,S)。保留除 (2,4,2,1)、(2,2,2,0) 外的 9 块，按下表添加 11 块构成 A。表中箭头为 W → E，C = {2,4,5}。

| (N,S) | 对每个 c ∈ C 添加 | 另外添加 | 块数 |
|---|---|---|---:|
| (4,1) | c → c | 4 → 2、5 → 2 | 5 |
| (2,0) | c → c | 2 → 4、4 → 5、5 → 2 | 6 |

将表中 11 块的箭头全部反向，保留其余 9 块，得到 B。可在 [counterexample()](collect20.py) 查看生成代码。

* **两者都非周期。** A 和 B 都包含完整的 T0，因此能铺满平面。仅在东西边把 4、5 改回 2，二者的任何铺砌都会投影到 T0。若存在非零周期，投影后仍保留该周期，与 T0 的非周期性矛盾。这个构造没有要求集合在删砖意义下极小。
* **两图同构。** 对每个 c ∈ C 交换顶点 (E,c) 与 (W,c)，其余顶点固定，便给出同构。两图都是 42 个顶点、91 条边，编码见表末两行。
* **两集合不等价。** A 的东边各色出现次数排序为 (3,3,3,3,3,5)。B 的东边为 (3,3,3,3,4,4)，西边为 (2,3,3,3,4,5)，南北边各只有 5 色。B 的任何一边都无法匹配 A 的东边，而全局对称和双射改色必须保留这种计数。

因此可先用 graph6 分组，再对同码的集合调用 `known.equivalent` 或比较 `canonical_form`。

## 复算

在本目录使用仓库的 Python 环境（含 python-sat、sympy）和 SageMath。未指定上游文件时使用同一构图规则的离线实现。

```sh
python3 collect20.py | sage -python graph20.py > check.tsv
cmp check.tsv graph20.tsv
```

本次使用 SageMath 10.9，直接加载下载的 develop 分支 `wang_tiles.py`，并逐图与离线实现比对。已核对每组的 8 个对称像。为复现示例 `R_??G??@_aCcGiGS@G_p?Q?YOG?B_g`，显式调用 `canonical_label(algorithm="sage").graph6_string()`。本机默认的 Bliss 会给同一张图不同的顶点编号。

```sh
python3 collect20.py | sage -python graph20.py /path/to/slabbe/wang_tiles.py > check.tsv
```

本次上游文件 SHA-256 为 `98345a1d225a0c8eb5c888b75bcfa7490c99bf1df5d43c2702575b1ef6a55468`。
