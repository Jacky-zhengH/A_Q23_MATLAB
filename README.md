# 华数杯A题 Q2/Q3 Monte Carlo渗流模型

本目录是与 `A_Q1_MATLAB` 完全隔离的 MATLAB R2016a 工程。V1 只完成正确性硬门和 200 次串行 Pilot；不会自动启动 5000 次以上的正式 Monte Carlo。题意逐项摘录与“题目规定/建模假设”的边界见 [docs/Q23_problem_notes.md](docs/Q23_problem_notes.md)。

## 1 题目要求

微构体是边长 10000 nm、中心位于原点的立方体。介质 A 是长度 5000 nm、半径 30 nm 的实心平端直圆柱。仅 `x=-5000` 和 `x=+5000` 两面带电；介质—介质或介质—电极最短距离不超过 1.8 nm 即导通。越界部分按题目给出的相对面平移规则回到盒内。Q2 要求 0.50%、0.60%、0.70%、1.00% 四档导通概率；Q3 要求导通概率不低于 90% 的最低体积分数，并报告到百分号后两位。

## 2 Q1可复用物理内核

从 Q1 当前已验证版本复制到 `src/common/geometry/` 的独立副本为：

- `wrapSegmentToBox.m`
- `segmentSegmentDistance.m`
- `gjkCylinderDistance.m`
- `cylinderSupport.m`
- `cylinderPlaneDistance.m`
- 必需辅助函数 `extractBoundaryEvents.m`

Q23 不通过路径依赖 Q1，未复制附件坐标重构、Endpoint Unwrap、Group 1 upper-bound、Excel 恢复或 Q1 绘图代码。

## 3 Q2/Q3统一建模思想

每个 Trial 一次生成按 `MediumID=1,...,Nmax` 排序的完整介质集合。定义

```text
Nc = min{n : LEFT 与 RIGHT 在前 n 根介质形成的物理图中连通}.
```

若 `Nmax` 内不贯通，记 `Nc=Inf`。一条 Piece—Piece 真实边的激活根数是两端 MediumID 的最大值；Piece—电极边的激活根数是该 Piece 的 MediumID。按激活根数递增向带路径压缩和按大小合并的 Union-Find 加边，第一次左右电极同根时返回 `Nc`。

重复 M 个 Trial 后，任意根数 n 的概率估计为

```text
pHat(n) = (1/M) * sum_r I(Nc(r) <= n).
```

因此 Q2 四档和 Q3 经验临界点共享同一组 `Nc`，不运行两套 Monte Carlo。

## 4 介质数量与体积分数

单根介质与立方体体积为

```text
VA    = pi * R^2 * LA,
Vcube = Lbox^3.
```

目标体积分数对应的离散根数为

```text
n(phi) = round(phi * Vcube / VA).
```

代码由公式重新计算得到 354、424、495、707 根，并同时输出目标体积分数和取整后的实际体积分数，绝不把这四个数当作唯一数据源。

## 5 随机位置模型

这是建模假设而非 PDF 指定分布。每根介质中心的三个坐标独立服从 `U(-5000,5000)`；介质之间独立且允许贯穿/重叠，不进行碰撞排斥或重采样。

## 6 球面各向同性方向模型

令

```text
z ~ U(-1,1),  theta ~ U(0,2*pi),
u = (sqrt(1-z^2)cos(theta), sqrt(1-z^2)sin(theta), z).
```

完整轴段端点为

```text
P1 = C - (LA/2)u,
P2 = C + (LA/2)u.
```

这种采样使球面面积均匀；没有采用会偏向两极的 `polar angle ~ U(0,pi)`。

## 7 周期边界处理

`wrapSegmentToBox` 在轴段与所有周期边界的参数交点处分段，再把每段整体平移到 `[-5000,5000]^3`。每个 GeometryPiece 保存 `MediumID`、`PieceIndex`、`Start`、`End`、`Translation`、`PieceLength` 和 `BoundarySequence`。测试覆盖 1/2/3/4 Piece、多轴同点事件、盒内约束和总长度 5000 nm。

物理图严格沿用 Q1 已锁定规则：同一 Medium 的不同 Piece 不因 MediumID 相同而自动连接，只有满足真实盒内几何接触条件才可能产生物理边。周期边界的几何状态与带电/连通状态是两件事。

## 8 三级碰撞筛选

每个 Piece 的轴段 AABB 在六个方向各扩张

```text
margin = R + gap = 31.8 nm.
```

两边都扩张，故相交检查是保守 Broad Phase：可产生 False Positive，但不允许 False Negative。静态 Sweep-and-Prune 按 `xmin` 排序，维护尚未在 X 方向分离的 active list，并检查 Y/Z 区间重叠。同 Medium pair 直接跳过。

随后对 AABB 候选计算有限轴段距离；只有

```text
d_axis <= 2R + gap = 61.8 nm
```

才调用实心平端有限圆柱 GJK。最终只在 `d_exact <= 1.8 nm` 时建物理边。电极接触独立使用精确的圆柱支撑范围到 `x=+-5000` 平面的距离；Y/Z 面不是电极。

Q23 的 GJK 停止容差为 `1e-8 nm`。固定 Pilot 退化对表明：在约 `10^3 nm` 坐标尺度上，`1e-9 nm` 会因舍入停滞，即使 1000 次仍返回同一距离但不触发收敛；`1e-8 nm` 在 10 次内收敛到相同的 `0.896824227094 nm`。该容差仍比 1.8 nm 导通阈值小八个数量级，并已加入固定回归测试。

## 9 增量Union-Find与Nc

Piece 节点和两个电极节点共同构成图。所有真实边按 `ActivationCount` 排序；从 n=1 到 `Nmax` 激活当轮边并做 Union。Union-Find 使用 path compression 和 union by size，单 Trial 只构图一次。

## 10 Monte Carlo概率估计

每个 Trial 只生成一次 `Nmax` 根介质，Q2 四档都读取前 n 根。因此对每个 Trial 必有

```text
Y354 <= Y424 <= Y495 <= Y707,
Y(n) = I(Nc <= n).
```

随机数规则为 `rng(BaseSeed + trialIndex,'twister')`。相同 `BaseSeed` 可完整复现实验。

## 11 Wilson置信区间

对 K/M 的二项比例，令 `p=K/M`、`z=1.96`：

```text
center = (p + z^2/(2M)) / (1 + z^2/M),
half   = z/(1+z^2/M) * sqrt(p(1-p)/M + z^2/(4M^2)),
CI     = [center-half, center+half].
```

V1 输出 Wilson 95% 区间，不以 `p +- SE` 代替。

## 12 Q2读取方式

运行后读取 `output/V1/tables/pilot_q2_probability.csv`。四行分别给出根数、目标/实际填充率、导通次数、Pilot 概率和 Wilson 95% CI。这些仅为 200 次 Pilot 粗估，不是正式答案。

## 13 Q3读取方式

经验 CDF 为 `pHat(n)=mean(Nc<=n)`，Pilot 临界根数定义为

```text
n90 = min{n : pHat(n) >= 0.90}.
```

离散体积分数增量是 `DeltaPhi=VA/Vcube`。若 `Nmax` 内达到 90%，输出 `PILOT` 临界根数和对应实际体积分数；否则输出 `NOT_REACHED_WITHIN_NMAX`，绝不外推。PDF 要求最终结果精确到百分号后两位，但根数是离散变量；正式阶段应先报告离散根数与实际体积分数，再按题目显示精度舍入，不用插值伪造更高物理精度。

## 14 正确性验证

`scripts/run_q23_tests.m` 的硬门包括：

- 体积分数根数重算；
- 100000 个方向的一阶/二阶矩及单位长度；
- Boundary 1–4 Piece、多轴同点、盒内和长度守恒；
- 轴段距离与 GJK side-side、flat-end、intersection、symmetry 回归；
- 增量 Union-Find 首次贯通数与“无隐藏同 Medium 连接”；
- 嵌套单调性、Wilson 公式和固定种子复现性；
- 20 个随机小样本的 Fast edge set 与 Brute edge set 完全一致，且 `Nc_fast==Nc_brute`。

任何硬门失败都会抛错并阻止 Pilot。

## 15 V1 Pilot结果

**PILOT ONLY（200 Trials，不是正式 Q2/Q3 答案）：**固定种子 `20260810` 至 `20261009` 已全部完成。墙钟时间 308.569 s，平均核心 Trial 1.54202 s。

| MediumCount | 实际体积分数 | 导通数/200 | Pilot 概率 | Wilson 95% CI |
|---:|---:|---:|---:|---:|
| 354 | 0.50045571% | 19 | 0.095 | [0.061663, 0.143603] |
| 424 | 0.59941588% | 54 | 0.270 | [0.213234, 0.335436] |
| 495 | 0.69978976% | 94 | 0.470 | [0.402046, 0.539084] |
| 707 | 0.99949770% | 199 | 0.995 | [0.972226, 0.999117] |

199 个 Trial 在 `Nmax=707` 内得到有限 `Nc`，范围 243–697，中位数 505；1 个 Trial 在当前范围内未贯通。经验 CDF 首次达到 0.90 的值为 `Nc=627`，对应实际体积分数 0.88640037%，按题目显示精度为 0.89%。这只是 **PILOT Q3**，不作为正式临界答案。

## 16 性能分析

设 GeometryPiece 数为 P。暴力参考法需要约 `O(P^2 * GJK)` 的最坏工作量（本工程在进入 GJK 前仍使用安全轴距排除，但必须遍历全部 Piece pair）。快速法的 Sweep-and-Prune 约为

```text
O(P log P + K),
```

其中 K 是 AABB 候选数；轴距筛选继续压缩真正 GJK 次数。Union-Find 处理 E 条边的复杂度近似 `O(E * alpha(P))`。加速层只允许 False Positive，绝不能产生 False Negative，因此不以牺牲精确几何判定换速度。

每个 Trial 记录候选数量以及 Generate、Wrap、SAP、Axis、GJK、DSU 与总耗时；`performance_summary.csv` 给出均值、中位数和最大值。

本轮平均每 Trial 有 1236.33 个 Piece、763808.03 个全部 pair，经保守 AABB/SAP 后剩 18920.26 个，轴距筛选后剩 639.58 个并调用同样数量的 GJK，最终平均 630.78 条真实几何边。平均耗时中 Wrap 0.1260 s、SAP 0.0264 s、Axis 0.4369 s、GJK 0.9402 s、DSU 0.00572 s；GJK 是当前主要成本。首 20 个 Trial 平均 1.5669 s，末 20 个平均 1.5489 s，未观察到随 Trial 数增长的性能恶化。

## 17 下一阶段正式Monte Carlo计划

V1 停在 200 次 Pilot。根据实测平均 Trial 时间线性估算 2000/3000/5000 次耗时，并结合 Q2 Wilson 区间宽度、Q3 是否在 `Nmax` 内达到 90% 决定正式 Trial 数与是否提高 `Nmax`。本入口不使用 `parfor`、GPU、复杂 3D hash、Q4 介质 B、插值或正式 5000 次计算。

按 Pilot 墙钟均值 1.54284 s/Trial 线性估计：2000 次约 51.4 分钟，3000 次约 77.1 分钟，5000 次约 128.6 分钟（2.14 小时），不含重新跑硬门和少量绘图时间。

## 运行入口

在 MATLAB R2016a 中：

```matlab
cd('D:\HSMC2026\A_Q23_MATLAB');
setup_project();
run_q23_tests();   % 只跑测试
run_q23_pilot();   % 先跑硬门，再跑200次Pilot
run_q23_v1();      % 完整V1流程
```

计算和绘图均串行。绘图为独立的轻量不可见 2D figure；单张图失败会记录在 `output/V1/logs/figure_generation.log`，不改变已完成的核心计算和 CSV。

## V2 正式Monte Carlo

V2 位于分支 `q23-v2-formal-3000`，冻结 V1 的随机模型、边界处理、Piece 级连接规则、31.8 nm AABB、61.8 nm 轴距阈值、1.8 nm GJK判据、`1e-8 nm` GJK容差、ActivationCount、Union-Find 与 Wilson 公式。

正式配置为 3000 个串行 Trial，`Nmax=707`，种子为 `30260809+TrialIndex`。每25个 Trial 采用临时文件—主文件—备份文件方式保存 `-v7` checkpoint，每100个 Trial 保存CSV快照；重新调用计算入口会跳过已完成 Trial。单 Trial 普通异常只允许同种子立即重试一次，第二次失败即停止。GJK不收敛不会被擅自判为接触或不接触，而会保存固定种子的Piece诊断文件并停止。

Formal Gate 包括 V1 全回归、8个人工筛选边界案例、5个有限 `Nc` 临界密度 Fast-vs-Brute 案例和1个满规模707根案例。Expanded AABB及61.8 nm轴距剪枝在理论上为保守必要条件，不会主动删除满足真实接触条件的候选；此外通过人工边界案例、随机小规模样本、临界区样本和满规模样本，验证快速实现得到的物理边集合与暴力参考实现一致。

计算与绘图严格分离：

```matlab
cd('D:\HSMC2026\A_Q23_MATLAB');
setup_project();
run_q23_v2_validation(); % 只执行正式Hard Gate
run_q23_v2_compute();    % Gate + checkpoint/resume + 3000 Trials，无图形
run_q23_v2_figures();    % 仅在3000/3000完成后读取MAT绘图
```

正式结果写入 `output/V2/`。Q2 输出四档概率和Wilson 95%区间；Q3输出离散 `n90`、完整精度与题目两位格式的体积分数，以及固定独立种子的2000次Bootstrap百分位区间。Bootstrap保留 `Inf` 并报告finite rate，不使用连续插值伪造离散根数之外的物理精度。

## V3 正式Monte Carlo扩展

V3 位于分支 `q23-v3-formal-5000`，保持 V2 的物理模型、几何核心和前3000个正式 Trial 完全不变。首次运行时，程序会从 `output/V2/q23_v2_formal_results.mat` 导入并硬校验 V2 状态，包括3000/3000完成标志、Q2导通数 `[225 648 1426 2986]`、Q3离散临界根数 `N90=609`，以及种子序列 `30260809+TrialIndex`。V3 checkpoint 的总长度为5000，计算入口只会执行尚未完成的 Trial 3001–5000；中断后重新运行同一入口即可续算。

V3 全部新文件只写入 `output/V3/`。Q2正式表增加二项比例标准误，并同时提供概率比例与百分数；收敛表使用 `M=[100 200 500 1000 1500 2000 3000 5000]`，论文版省略3000行。Q3使用5000次固定独立种子的bootstrap，临界根数区间采用离散nearest-rank次序统计量，不对整数根数作连续插值。论文图与计算严格分离，使用SimSun（不可用时Microsoft YaHei）、白底和300 dpi PNG。

在 MATLAB R2016a 中先验证实现；准备正式续算时再单独运行计算入口：

```matlab
cd('D:\HSMC2026\A_Q23_MATLAB');
setup_project();
run_q23_v3_tests();          % 迁移、仅2个新增Trial的resume及表图测试
run_q23_v3_compute();        % 只续算Trial 3001--5000，无图形
run_q23_v3_paper_figures();  % 仅在5000/5000完成后运行
```

测试生成的合成后缀和图表只存在于 `output/V3/validation/`，不是正式Q2/Q3结果。正式论文图入口在5000/5000完成前会拒绝运行。本阶段不包含Q4。
