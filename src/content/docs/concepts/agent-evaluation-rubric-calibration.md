---
title: Agent Evaluation Rubric Calibration
created: 2026-07-31
updated: 2026-12-26
type: concept
tags:
  - agent
  - evaluation
  - validation
  - harness
  - workflow
sources:
  - raw/articles/langchain-similarweb-long-form-agent-report-evaluation-2026-07-29.md
  - raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md
  - raw/articles/langchain-human-insight-strategic-advantage-agents.md
  - https://arxiv.org/pdf/2306.05685v4
  - https://arxiv.org/pdf/2301.09633v4
  - https://arxiv.org/html/2605.06939v1
  - https://machinelearningmastery.com/the-complete-guide-to-llm-evaluation/
  - https://arxiv.org/html/2601.08654v3
  - https://arxiv.org/html/2601.04171v1
  - https://arxiv.org/html/2605.18261v1
status: stable
description: 说明评分器选择、可执行锁定 Rubric（Rulers）、上下文动态验证器（Agentic Rubrics）与裁判回归，并结合
  MT-Bench 偏差分类、Rogan–Gladen 与 PPI 诊断和校准 Agent 评测器。
aliases:
  - rubric-calibration
  - evaluator-calibration
  - 评测评分尺校准
  - Agent裁判校准
volatility: medium
review_by: 2027-02-14
verified_at: 2026-11-02
---

# Agent Evaluation Rubric Calibration

## Summary

Agent 评测器本身也是需要调试的测量系统。聚合分数只能指出“哪里可能变化”，不能单独证明真实回归；当分数、逐项评语、人工复核或 Trace 互相冲突时，应先校准 Rubric，再修改 Agent。

本页提炼自 [langchain-similarweb-long-form-agent-report-evaluation-2026-07-29](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-similarweb-long-form-agent-report-evaluation-2026-07-29.md)，并与 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 和 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation) 衔接。

章节路由：`Match the evaluator to the output shape` · `评分器选择与可审计 Rubric` · `Treat the score as a diagnostic pointer` · `Audit the ruler before changing the Agent` · `Efficiency rubric must respect the execution contract` · `Turn expert review into reusable evaluation data` · `Calibration loop` · `Evidence boundary` · `AI Agent mapping` · `Relations`

## Match the evaluator to the output shape

- 答案形状明确的普通问答，可以组合确定性工具/结构检查与基于 Golden Answer 的语义等价判断。
- 开放式长篇报告不存在唯一正确文本，应按来源整合、忠实度、论证质量、完整性等维度分别设置带锚点的 Rubric，并与已接受基线做 A/B 比较。
- 基线是比较参照，不是 Ground Truth；新旧报告可以采用不同但同样有效的分析路径。

## 评分器选择与可审计 Rubric

Bala Priya C 的 [The Complete Guide to LLM Evaluation](https://machinelearningmastery.com/the-complete-guide-to-llm-evaluation/)（2026-11-13）补充以下设计方法；于 2026-11-15 核对原文相应章节，仅核对本节新增内容，不刷新全页验证日期。

- **选择足以表达约束的最低复杂度评分器。** 格式、长度、必填字段等确定性约束交给代码；有参考答案时检查任务所需的精确匹配或语义等价；忠实度、帮助性等难以形式化的标准才引入模型裁判。结构合法、语义相似与事实正确是不同结论，不能互相代替。
- **Rubric 写清四项。** 评价标准、允许使用的输入与证据、逐项检查步骤、严格输出结构。用可观察行为和正反锚点代替“答案好不好”；主张支持判断应能回溯到具体证据。
- **模型判断，程序聚合。** 逐条记录事实主张及其支持标签，由代码计算聚合结果，而非只让模型凭整体印象给分。确定性聚合不使上游的主张拆分和支持判断变得确定。

**[推论] 工程边界：** 空主张列表需区分确实不适用与拆分失败；证据不足、输出截断、解析失败应保留为未决或评测失败，不默认计为通过。汇总时同时披露未评分状态与覆盖范围，避免仅删除异常样本后报告高通过率。主张支持率只衡量已表达内容的忠实度，不能证明来源真实、时效正确或答案完整；关键遗漏应另设完整性检查。

### 裁判也需要回归测试

原文建议将人工标注集作为裁判自身的回归集，修改裁判提示或模型后重新比较。**[推论]** 比较时固定并记录案例、被评输出、可见证据、标签依据及裁判模型、Rubric、聚合规则版本；先保持被评系统输出不变以定位尺子变化，再评估系统版本差异。保留逐例分歧，不只比较平均分；调参集与独立复核集分开，避免反复迎合相同标签。

温度设为零或多数投票只能缓解部分波动，不能消除系统偏差，也不构成独立事实验证。本文不要求为每个任务新增裁判或评测平台。

## Treat the score as a diagnostic pointer

一次可信诊断至少应能下钻到：

1. 哪些 Case 发生变化；
2. 哪些评分维度发生变化；
3. evaluator 的评语如何解释该分数；
4. 来源忠实度检查发现了什么；
5. Trace 中的工具选择、检索和合成行为发生了什么。

这与 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation) 的失败信号 → 证据 → 根因 → 最小修复闭环相接：评分异常只是失败信号，逐例评语、Trace、确定性检查和人工复核才是定位根因的证据。

## Audit the ruler before changing the Agent

出现以下任一信号时，应暂停仅依据该分数做发布或回滚决定，并先审计 Rubric：

- 聚合分数与逐例人工复核持续冲突；
- evaluator 评语指出明显缺陷，但对应分数仍然较高；
- 两个维度奖励相反行为，例如“来源广度”奖励数量，而“归因精度”惩罚模糊来源；
- “简洁度”权重压过“完整性”，导致需要方法、限制和上下文的战略报告被错误缩短；
- 调整 Agent 后只有总分变化，却无法从具体 Case、分项评语或 Trace 解释变化原因。

### LLM-as-a-Judge 的三大系统性偏差（MT-Bench 分类学）

[Zheng 等，MT-Bench §3.3–3.4](https://arxiv.org/pdf/2306.05685v4) 讨论了三种风险，证据强度各异。

| 风险 | 论文观察 | 校准建议（推论） |
| --- | --- | --- |
| 位置 | 表 2 对调同题两份相近回答的顺序，部分裁判随位置改变选择。§3.4 的保守做法只认两次都胜出的答案，换序不一致计平局。 | 同时报告换序不一致率，和两次均判平局的比例分开。换序一致也可能两次都判错。 |
| 冗长 | 表 3 取 23 份含编号列表的回答，把原列表改写后再插入一次。部分裁判更喜欢冗余版本，幅度因裁判而异。 | 用信息量相同、篇幅不同的样本查误奖。具名来源能否支撑关键主张要另查。该实验无法解释 Similarweb 个案的具体失分原因。 |
| 自我偏好 | 图 3(b) 比较排除平局后的胜率。部分裁判比人类更偏爱自己的回答，也偏爱其他模型。作者明确说数据不足以确认自我偏好。 | 分生成模型检查人机分歧，不能据此认定同一家族的裁判必然给高分。 |

## Efficiency rubric must respect the execution contract

[motherduck-jev-analytics-use-cases-2026-10-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md) 的工具效率评估明列“不计浪费”的产品动作：首次使用前各读一次指南、保存后立即查看结果、每次异步运行后等待一次；失败调用后一次纠正重试也不计浪费。它同时展示效率评分与主要浪费标签不一致的轮次，将其作为回查信号，而不是用任一标签自动裁定根因。

**[推论]** 将此方法迁移到其他 Agent 时，先明确其实际执行契约，再评价可省步骤：

- 必要的授权、前置读取与结果核验不应因增加调用而被惩罚；不能用“少调用”奖励跳过验证。
- 一次合理纠正重试与无新证据的重复失败应分开评价；案例的免罚清单与重试次数不作为通用豁免。
- 调用计数由确定性轨迹分析产生；是否必要仍需结合用户目标、依赖顺序与当时可见证据判断。
- 用“省略必要核验但调用更少”和“保留核验且完成任务”的相邻反例检查错误激励；分项标签冲突时回查 Trace，不直接修改 Agent。

条件性诊断的流程由 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 维护。本例只提供 Rubric 设计方法，未证明 judge 准确性或省略步骤的安全性，也不授权更改任何执行规则。

## Turn expert review into reusable evaluation data

[langchain-human-insight-strategic-advantage-agents](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-human-insight-strategic-advantage-agents.md) 提出三个原则：专家定义特定任务中的质量标准；审查上下文应支持该判断；将专家判断转化为可复用评估数据。文章展示的标注包含评分及其理由，既可暴露 Agent 的问题，也可指出 evaluator 奖励了错误行为或 Rubric 存在空白。

- **审查相关会话与工具结果，而不只看最终答案。** 原文建议以完整会话作为多轮 Agent 的审查单元；其 Fetch Rewards 案例也说明，单轮输入输出只是起点，还需核对真实工具调用、商品规格和该用户实际可用的优惠。流畅或局部正确不等于符合用户意图。
- **保存理由与未确定事项，不只保存分数。** 把标签绑定到对应交互，并记录核对了什么、哪项证据支撑评分、哪里仍有歧义，以及什么行为才算合格；不把“未通过”直接当成根因。
- **用人工与自动评分的分歧校准评测器。** 原文给出对齐 LLM judge、修正反复漏检的在线 evaluator、将高质量人工标注样本纳入 golden dataset 的路径。更新后的评测仍需在相应交互或后续数据上核对，不能仅凭标签增加就声称 Agent 改善。
- **把核验后的代表性案例变成可复用参照。** 后续 Agent 或提示词变动时，用这些案例做离线比较，而不是每次从零询问专家。如何修复具体失败及选择回归工件，继续由 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation) 维护，不另建一套闭环。

**[推论]** 将此方法迁移到其他工作流时，审查范围应覆盖足以解释该错误的用户目标、会话和工具证据，不等于对每个任务固定安排完整人工审查。人工与 judge 不一致时，先区分 Agent 行为、工具/数据结果与评分标准的问题；专家标注是有适用范围、可能存在分歧的参照，不是无需核验的客观真值。上述方法不要求采用 LangSmith 或默认新增标注平台、人工门禁或自动评测任务。

### 小样本专家标注与大规模自动裁判的统计偏差校正（Rogan–Gladen 与 PPI）

**二值通过率。** 约定 1 表示通过。令 $Z$ 为人工参照，$\hat Z$ 为裁判标签，$\theta=\Pr(Z=1)$。在有配对标签的校准集上，灵敏度 $q_1$ 的估计以人工判通过者为分母，统计裁判也通过的比例。特异度 $q_0$ 的估计以人工判失败者为分母，统计裁判也判失败的比例。缺少任一类就无法从该样本估齐两项。

按 [Fiedler §3.1–3.3，式 (1)](https://arxiv.org/html/2605.06939v1)，总体表观通过率为 $p=\theta q_1+(1-\theta)(1-q_0)$。由此可得

$$p-\theta=(1-\theta)(1-q_0)-\theta(1-q_1).$$

右侧是误放过减误拦截在**全部样本**中的概率。两项在特定通过率下可能抵消，所以总分相符仍需检查两类错误。

**Rogan–Gladen（RG）。** 若校准集中两类条件错误率均可估计且适用于目标输出，令 $\hat p$ 为目标样本中裁判判通过的比例，反解得

$$\hat{\theta}_{\mathrm{RG}}=\frac{\hat p+\hat q_0-1}{\hat J},\qquad \hat J=\hat q_1+\hat q_0-1.$$

$\hat J$ 接近零会放大误差，等于零无法反解，负值提示检查标签方向与抽样波动。估计值可能越界，截到 $[0,1]$ 也不能保证无偏。跨模型共用校准集前须分别核对两项条件错误率，单看 $\hat J>0$ 不够。区间应同时反映校准和测试抽样误差，同题比较保留配对关系（同文 §4）。

**原表反例。** [Fiedler §6 表 2，附录 E.2–E.4](https://arxiv.org/html/2605.06939v1) 的 MMLU-Pro 生物学子集共 717 题，随机取三分之一校准，其余测试。以 Gemma 3 12B 减 Qwen 2.5 7B 计，测试集答案标签给出的准确率差为 **+4.8 个百分点**。用 Mistral Large 作裁判、只用 Qwen 的标签校准两模型时，共享 RG 估计的 bootstrap 中位数却为 **−33.0 个百分点**。该结果说明共享校准可能把比较方向判反，幅度限于这组数据与判分设置。

**预测驱动推断（PPI）。** [Angelopoulos 等 §1.2–1.3](https://arxiv.org/pdf/2301.09633v4) 的均值示例也适用于二值标签。设评分器 $f$ 已固定且独立于本次数据，两批样本从同一总体独立同分布抽取。对 $N$ 条未人工标注样本的自动均分，加上 $n$ 条独立标注样本中人工分 $Y_i$ 与对应自动分的平均差。

$$\hat\theta_{\mathrm{PPI}}=\frac1N\sum_{j=1}^{N}f(\tilde X_j)+\frac1n\sum_{i=1}^{n}\bigl(Y_i-f(X_i)\bigr).$$

**[推论]** 专挑低分、争议或已知失败案例有助于改 Rubric，却不能直接套用上述随机抽样公式估计总体表现。若人工复核样本来自同一批自动打分结果，也需按实际抽样设计处理依赖。

### 可执行锁定 Rubric 与上下文动态验证器（Rulers / Agentic Rubrics）

下列工作分别处理文本分档、补丁排序和训练奖励，验收目标各不相同。

- [Rulers v3，§3 表 1、式 (5)–(6)](https://arxiv.org/html/2601.08654v3) 对同一文本评分任务锁定一套标准，按条目核对引用证据。在人工标注的校准集上用二阶多项式特征拟合岭回归，再通过单调分位数映射对齐人工分档。两步拟合结果在留出集上固定。
- [Agentic Rubrics §3.1–3.2](https://arxiv.org/html/2601.04171v1) 让代理查阅仓库并为具体问题生成 `rubrics.yaml`，用加权的逐项二值判断重排候选补丁。排序分不能代替运行测试的结果。
- [Knowledge-to-Verification §3.2–3.3](https://arxiv.org/html/2605.18261v1) 把推理核验拆成是非项，仅当最终答案匹配参考答案时才把清单通过率计作推理奖励。该机制依赖可核验的答案。

**[推论]** 动态生成清单时，保留生成所依据的上下文版本、清单和评分记录。抽查清单是否遗漏关键约束。

## Calibration loop

1. 明确当前改动假设和预期改善的质量维度。
2. 先运行小规模评估，定位发生变化的 Case。
3. 检查分项得分、评语、忠实度结果和 Trace，而不是只看平均分。
4. 审计维度是否重复、冲突或产生错误激励。
5. 将评分锚点改写为真正需要的行为。例如，与其奖励来源数量，不如奖励“具名、相关、可验证，并绑定具体论断”的来源。
6. 用同一批 Case 重跑并与已接受基线比较，确认分数和评语对齐后，再决定合并、迭代或回滚。

## Evidence boundary

Similarweb 案例来自单一内部工作流，文章没有公开 Benchmark 数据集、统计不确定性、跨模型对照实验或可泛化的权重配置。因此应保留“评测器本身需要校准”的方法论，不把 Similarweb 的具体 Rubric、分数锚点或 LangSmith 产品依赖直接设为 AI Agent 默认规则。

Human insight 文章是围绕 LangSmith 功能和一个客户案例的厂商方法说明，没有提供人工审查成本、效果提升或专家一致性的量化对照；它支持上述方法线索，不足以证明人工审查必然优于自动评估、已提升通过率或在所有业务中划算。

Machine Learning Mastery 是方法教程，示例标注量和一致性指标不能证明某个裁判足以用于发布。上述论文支持各自的实验观察和方法，不提供跨场景通用阈值，本页未复跑实验。

## AI Agent mapping

- Wiki：本页保存评测尺失准的概念、诊断信号和校准步骤。
- Project/evaluator：只有真实评测出现分数与证据冲突时，才在所属项目按原 Case 加一个相邻反向 Case 做有界校准。
- Active workflow：本页不授权修改 AI Agent skills、memory、runtime、cron、MCP、gateway、wrapper 或 provider 路由。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- depends_on: [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation)
- related: [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)

