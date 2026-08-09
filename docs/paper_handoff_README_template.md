# Q2/Q3论文数据交接

本目录仅包含论文撰写所需的正式表格和图片。所有结果来自已经完成的5000次正式Monte Carlo样本，本次交接未重新执行Monte Carlo计算。

## 1 Q2正式结论

| 目标体积分数/% | 介质A数量 | 实际体积分数/% | 导通次数 | 导通概率/% | SE/% | Wilson 95% CI/% |
|---:|---:|---:|---:|---:|---:|---:|
{{Q2_ROWS}}

完整数据见 [`tables/{{Q2_TABLE}}`](tables/{{Q2_TABLE}})。四档结果共享同一组5000个嵌套Trial，不是分别进行的独立Monte Carlo实验。

## 2 图6说明

[`figures/{{FIGURE6}}`](figures/{{FIGURE6}}) 展示四个设计体积分数下的正式导通概率。横坐标采用目标体积分数0.50%、0.60%、0.70%和1.00%，实际离散体积分数列于上表。

图6按论文展示格式采用正态近似±1.96SE；正式数值表同时给出Wilson 95%置信区间。附加的Wilson CI版本可用于模型验证或附录。

## 3 Monte Carlo收敛性

| 模拟次数 M | 导通次数 | 导通概率/% | SE/% | 95% CI |
|---:|---:|---:|---:|---:|
{{CONVERGENCE_ROWS}}

图7见 [`figures/{{FIGURE7}}`](figures/{{FIGURE7}})，对应表格见 [`tables/{{CONVERGENCE_TABLE}}`](tables/{{CONVERGENCE_TABLE}})。随着模拟次数增加，Monte Carlo估计的随机波动逐渐减小，在较大样本量下稳定于约{{FINAL_PROBABILITY}}%的邻域。该序列存在正常随机波动，不应表述为单调收敛。

## 4 Q3正式结论

5000次Monte Carlo估计得到90%导通概率对应的最小介质数量为{{N90}}根，对应实际体积分数约{{PHI90}}%，按题目精度报告为{{PHI90_REPORTED}}%。{{BOOTSTRAP_SAMPLES}}次bootstrap得到N90的95%区间为[{{N90_LOW}}, {{N90_HIGH}}]根，体积分数95%区间约为{{PHI_LOW}}%～{{PHI_HIGH}}%，finite rate为{{FINITE_RATE}}。

图8见 [`figures/{{FIGURE8}}`](figures/{{FIGURE8}})，完整表格见 [`tables/{{Q3_TABLE}}`](tables/{{Q3_TABLE}})。

## 5 统计方法

导通概率估计采用 `p_hat = K/M`，标准误差为 `SE = sqrt(p_hat*(1-p_hat)/M)`。图6的误差棒为 `±1.96*SE`；正式表格额外保留Wilson 95%置信区间，以提高接近0或1概率时的区间稳健性。

## 6 数据来源

5000个正式Nc样本来自上级目录的 `tables/formal_nc_samples.csv`，冻结结果载于 `q23_v3_formal_results.mat`。Q2四档使用同一组Nested Trial序列的不同介质数量前缀，不是由四组独立随机实验拼接而成。

## 7 算法效率支撑

平均每个Trial包含约{{PAIR_MEAN}}个理论Pair；经过SAP筛选后约剩{{SAP_MEAN}}个候选，轴距筛选后约剩{{AXIS_MEAN}}个候选，实际GJK调用约{{GJK_MEAN}}次，最终真实边约{{TRUE_EDGE_MEAN}}条。三级筛选显著降低了精确几何计算量。数据见 [`tables/{{PERFORMANCE_TABLE}}`](tables/{{PERFORMANCE_TABLE}})，图9可作为方法部分或附录材料。

正式中文图片使用字体角色：{{FONT_ROLE}}。所有图片均为白底300 dpi PNG。
