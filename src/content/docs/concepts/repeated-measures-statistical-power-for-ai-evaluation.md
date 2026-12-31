---
title: 少样本 AI 评测中的重复任务、伪重复与统计功效
created: 2026-08-09
updated: 2026-12-26
type: concept
tags:
  - agent
  - evaluation
  - validation
  - research
sources:
  - raw/articles/towardsdatascience-statistical-power-more-problems-2026-08-04.md
  - https://biomedical-sciences.ed.ac.uk/sites/default/files/2024-08/Hurlbert%20article%201984.pdf
  - https://www.scb.se/contentassets/ca21efb41fee47d293bbee5bf7be7fb3/methods-for-design-effects.pdf
  - https://web.stanford.edu/~clark/1970s/Clark%2C%20H.H.%20_Language%20as%20fixed%20effect%20fallacy_%201973.pdf
  - https://arxiv.org/html/2411.00640v1
status: stable
description: 结合 Hurlbert 伪重复、Kish 设计效应（DEFF）、Clark 语言固定效应谬误（min F'）与 Miller
  聚类标准误，区分参与主体数、任务数与有效独立样本量。
aliases:
  - repeated-measures-power
  - pseudo-replication-in-ai-evaluation
  - AI评测伪重复与统计功效
  - 设计效应与聚类有效样本量
volatility: low
review_by: 2027-10-24
verified_at: 2026-11-02
---

# 少样本 AI 评测中的重复任务、伪重复与统计功效

## Summary

先确定评测结论要覆盖哪些人、任务和运行条件。固定题集反复运行可以估计采样波动。要把结果推广到新题，还得估计题间差异。同题比较两个模型时先求配对差值，多题共用一份材料时再按材料分簇。报告时分列主体数、独立任务簇数、题数和每题运行次数。

这页基于 [towardsdatascience-statistical-power-more-problems-2026-08-04](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-statistical-power-more-problems-2026-08-04.md) 补充 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 的实验设计与统计功效层，也与 [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification) 关于“任务数量不等于评测多样性”的边界相连。

## 核心问题：更多数据点是否真的增加证据

设有 `N` 个参与主体，每个主体完成 `M` 个任务。表面观测数是 `N × M`，但有效证据量取决于这些观测共享多少主体、任务和条件结构。

- 同一主体的多次结果共享能力、经验、疲劳等基线因素。
- 同一任务或同一模板生成的题目共享难度与结构。
- 主体可能对不同条件反应不同，任务也可能与条件发生交互。
- 因而 `N × M` 个观测通常不是 `N × M` 个独立样本。

例如，把同一仓库里十道题的分数当成来自十个独立仓库，会夸大跨仓库证据的覆盖面。题目正相关时，按独立观测估算总体均分的标准误还会偏小。

### 伪重复、设计效应（DEFF）与有效样本量渐近上限

[Hurlbert（1984），图 1 的 B-5 设计及第 198 页](https://biomedical-sciences.ed.ac.uk/sites/default/files/2024-08/Hurlbert%20article%201984.pdf) 说明了伪重复的一种情形。一个实验单元内取得多个样本，仍缺少可用于检验处理效应的独立重复。问题在于推断时认错了实验单元。

[Kish（1995），§5、§8](https://www.scb.se/contentassets/ca21efb41fee47d293bbee5bf7be7fb3/methods-for-design-effects.pdf) 用设计效应比较给定统计量在实际设计与简单随机抽样下的方差。**以下是等大簇均值的特例。** 设 $N$ 个簇独立，每簇 $m$ 个等权观测，边际方差相同，簇内任意两项的相关系数同为 $\rho\in[0,1]$。则

$$\mathrm{DEFF}=1+(m-1)\rho,\qquad N_{\mathrm{eff}}=\frac{Nm}{1+(m-1)\rho}.$$

$N_{\mathrm{eff}}$ 表示在这个均值的方差上等效的独立观测数。$\rho=0$ 时为 $Nm$，零相关本身不能推出独立。$\rho=1$ 时只剩 $N$。固定 $N$ 和 $\rho>0$，令 $m$ 增大，$N_{\mathrm{eff}}$ 趋于 $N/\rho$。

**[推论]** 簇大小不等、观测有权重或主体与题目交叉时，需要按实际设计估计方差。比较两个条件要分析差值的相关性，不能拿单个模型的 $\rho$ 代算，更不能把有效样本量当作实际抽到的独立任务数。

## 被试间设计：多做任务不能消除主体差异

在被试间设计中，不同主体只进入一个条件。增加每人的任务数可以更准确地估计该主体能力和任务难度，却不能排除两个条件恰好招募到不同能力主体的可能性。

因此，当主体数量较少且主体差异较大时，单纯增加任务通常只能有限改善条件效应的识别。[towardsdatascience-statistical-power-more-problems-2026-08-04](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-statistical-power-more-problems-2026-08-04.md) 的模拟结果只适用于对应参数。

## 被试内设计：重复任务何时能增加功效

在被试内设计中，同一主体完成多个条件，分析关注同一主体跨条件的差异。主体稳定基线可以部分抵消，多任务观测也能提供额外信息。

分析时要保留同一主体的配对关系，并考虑任务差异与条件交互。平衡条件顺序，记录学习、疲劳、缓存和记忆残留。即使重复测量能减小主体内噪声，想推广到更多主体或任务仍需覆盖相应的独立样本。

### 语言固定效应谬误、交叉随机效应与 Clark's $\min F'$

[Clark（1973），表 2 与式 (15)](https://web.stanford.edu/~clark/1970s/Clark%2C%20H.H.%20_Language%20as%20fixed%20effect%20fallacy_%201973.pdf) 讨论的是心理语言学实验。若分析只考虑被试抽样的波动，结论可能只适用于选中的词。表 2 第一项研究的 Homography 效应分别按被试、按词检验均达显著，合并考虑两种抽样变异的准 $F$ 检验未达显著。在可分别构造 $F_1$ 与 $F_2$ 的相应设计下，Clark 给出的保守下界是

$$\min F'=\frac{F_1F_2}{F_1+F_2}.$$

**[推论]** 若想同时推广到新参与者和新任务，且两者在设计中交叉，可考虑交叉随机效应模型，并依设计处理条件效应随主体或题目的变化。只比较两个指定模型时，可把模型版本作为固定条件，围绕抽取的任务做配对分析。Clark 的例子不能给出所有 AI 评测的假阳性率。

## 对 AI 与 Agent 评测的映射

以下是对 AI Agent/AI 评测的本地映射，均为 `[推论]`：

- 比较两个模型、Prompt、Agent harness 或工具策略时，如果同一批任务都由两个条件执行，优先考虑配对或被试内比较，而不是把两组结果当成互不相关。
- 同一模型在同一任务上的多次运行可用于估计随机性，但不能自动当成更多独立任务。
- 由 LLM 按模板扩增出的题目应按任务簇或子量表处理；在证明多样性前，不应按题目数量等比例增加置信度。
- 评测记录至少应区分主体/模型配置、任务或任务簇、条件、运行次数和顺序，才能判断适合的统计单元。
- 与 [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration)、[production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) 及 [agent-self-validation-loops](/concepts/agent-self-validation-loops) 配合使用：先确认评分尺稳定与单任务自验证边界清晰，再对照生产延迟/成本基线讨论样本结构和功效；错误的 Rubric 不会因样本增多而自动变正确。

### LLM 与 Agent 基准评测的聚类标准误与配对差值方差（Evan Miller 2024）

[Miller，§2–4](https://arxiv.org/html/2411.00640v1) 把题目视为从目标题目总体抽取的样本。按这个目标，三种计算各回答一个问题。

1. **同题重跑有什么用？** 设独立同分布抽到 $M$ 题，给定题目后独立同分布运行 $K$ 次，各题间运行独立。记每题的条件期望为 $\mu_i$，单次得分的条件方差为 $\sigma_i^2$。由 §3.1 的分解，题均分再等权平均所得 $\bar y$ 的方差为

   $$\mathrm{Var}(\bar y)=\frac{\mathrm{Var}(\mu_i)}{M}+\frac{\mathbb E[\sigma_i^2]}{MK}.$$

   增加 $K$ 只压低第二项。实作时用 $M$ 个观测题均分的样本标准差除以 $\sqrt M$ 估计标准误，不能再加一次题内噪声。若只问固定题集重复执行的波动，则条件于这批题，不计抽到不同题的变异。
2. **两版差多少？** 同题先取 $d_i=\bar y_{i,A}-\bar y_{i,B}$。题目独立时，配对均差的标准误估计为 $s_d/\sqrt M$，$s_d$ 是逐题差值的样本标准差（§4.2 式 (7)）。两版得分正相关时，配对可降低差值方差。实际相关程度要从数据判断。
3. **题目共享材料怎么办？** 多题共用一篇文章、同一道母题有多个译本时，按独立抽取的文章或母题分簇，同时报告簇数和题数。单模型按 §2.2 式 (4) 计入簇内协方差，配对比较按 §4.2 式 (8) 对差值分簇。**表 3 是虚构示例**。表 4 的实测 MGSM 行中，同批分数的标准误按题独立算为 0.86 个百分点，按簇算为 1.62 个百分点。该比例不能套用到其他任务。

**[推论]** 规划样本量前先定希望检出的最小差异、显著性水平和目标功效。用试点数据估计题内、题间和配对差值变异，再选择增题还是重跑。§5 的功效公式以独立题目为单位，少数簇不能靠扩大簇内题量满足这一前提。

## 最小设计检查

在设计小样本评测时先回答：

- 真正独立的实验单位是什么：人、团队、模型配置、会话，还是任务簇？
- 重复运行共享了哪些主体、任务、Prompt、上下文或环境状态？
- 条件是否由同一单位跨条件完成，能否进行配对比较？
- 任务之间是否足够不同，还是同一模板的近重复？
- 是否存在顺序、学习、污染、疲劳或缓存效应？
- 统计方法是否与主体 × 任务 × 条件结构一致？

## PIPS 的适用边界

原文提供 PIPS（Project Impossible Power Simulation）作为直觉工具和功效分析起点。它允许调整主体数、任务数、效应量、信度及主体/任务与条件的交互变异。

[towardsdatascience-statistical-power-more-problems-2026-08-04](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-statistical-power-more-problems-2026-08-04.md) 描述的浏览器实现使用 Clark 的近似。适合探索假设参数如何改变功效，本页没有独立验证它对真实 Agent 任务的预测能力。

## Evidence boundary

- Hurlbert、Kish 和 Clark 讨论各自的实验或抽样设计。迁移到 Agent 评测前需核对抽样单位、依赖关系和目标总体。
- Miller 的分析以题目抽样为出发点，表 4 为特定评测数据的观察结果。PIPS 的模拟值随参数而变，两者均不设通用样本量或发布门槛。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- depends_on: [agent-self-validation-loops](/concepts/agent-self-validation-loops)
- related: [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification), [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [agent-harness-search-regularization](/concepts/agent-harness-search-regularization)

