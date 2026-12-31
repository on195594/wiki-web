---
title: Agent 失败闭环评估
created: 2026-05-20
updated: 2026-12-26
type: concept
tags:
  - agent
  - evaluation
  - monitoring
  - closeout
  - workflow
sources:
  - docs:https://venturebeat.com/orchestration/langsmith-engine-closes-the-agent-debugging-loop-automatically-but-multi-model-enterprises-still-need-a-neutral-layer
  - https://arxiv.org/html/2406.12952v3
  - https://arxiv.org/html/2610.12289v2
  - https://arxiv.org/html/2503.13657v3
  - https://arxiv.org/html/2505.00212v3
  - https://arxiv.org/html/2607.09996v2
  - concepts/agent-pre-deploy-regression-and-trace-debugging.md
  - concepts/agent-evaluation-rubric-calibration.md
  - concepts/agent-closed-loop-learning-from-corrections-to-rules.md
  - concepts/multiagent-systemic-failure-modes.md
  - https://www.langchain.com/blog/how-we-rebuilt-langsmith-chat-into-a-persistent-agent
  - https://x.com/0xWhitemon/status/2119430401701621865
status: stable
description: 从 Harness、Loop、Graph 三层初筛定位取证点，区分执行缺陷、规约缺口与评测器失准，结合 MAST 与 Who&When
  的归因边界把可复发故障转为成对差分回归用例。
aliases:
  - failure-loop-evaluation
  - 失败防回归闭环
  - 故障闭环评测
  - Harness Loop Graph 故障初筛
volatility: medium
review_by: 2027-02-14
verified_at: 2026-11-02
---

# Agent 失败闭环评估

## Summary

遇到可复发的失败，先判断是执行偏离规约、规约缺失，还是评测器误判。修复后同时回放原失败样本和相邻合法样本，核实问题消失且正常行为保留。若工具报告成功但结果不可信，先看「评测器自检」中的占位符与截断写入案例。

如果只知道症状，先用 [Harness、Loop、Graph 三层初筛](#从失败症状定位排查层)确定要调取哪些记录，再验证原因。

章节路由：`定义与成对差分回归编译器（Failure-to-Regression Compiler）` · `背景与三路根因分流` · `AI Agent 适配原则` · `AI Agent 层级映射` · `失败信号类型` · `根因分类与自动归因边界` · `Closeout 模板与参数化闭环裁决矩阵` · `边界` · `Relations` · `Related`

## 定义与成对差分回归编译器（Failure-to-Regression Compiler）

[SWT-Bench v3 §3.1、图 1](https://arxiv.org/html/2406.12952v3) 用同一测试在修复前失败、修复后通过（`Fail-to-Pass`）来判定复现。两版都通过（`Pass-to-Pass`）的测试可以检查已有行为，却不能证明复现了这次故障。

[TestPrism v2 §2.6](https://arxiv.org/html/2610.12289v2) 进一步检查**同一测试能否区分不同实现**。联合成功要求在初始程序上失败、接受所选全部合法实现、拒绝所选全部错误实现。只要候选集合保留同一个参考修复，联合成功率就不会高于单参考成功率。这个上界来自判据，和失败样本的构成无关。

[同文图 4(b)、附录 D.3.1](https://arxiv.org/html/2610.12289v2) 另做抽样归因。每个模型家族只选联合成功率最高的配置，六个配置各抽 50 条失败轨迹，排除 14 条超时后，286 条中有 143 条归为断言问题，其他属于覆盖缺口或测试执行逻辑错误。这里的分母是筛选后的失败轨迹，不能解释为所有测试中有一半断言错误。

**[推论] 把故障留作回归用例。** 另一个值得检查的维度是**同一修复能否处理不同输入**。下表以截断写入故障为例。

| 检查对象 | 修复前 | 修复后 |
| --- | --- | --- |
| 原失败输入，写入内容被截断 | 错误地写入半份文件，测试失败 | 拒绝不完整请求且原文件不变，测试通过 |
| 相邻合法输入，写入内容完整 | 回读与预期一致，测试通过 | 仍能写入并回读全文，测试通过 |

再用“拒绝所有写入”的错误补丁检验这对测试。它能通过第一项，却会被第二项拦下。用例只覆盖选中的输入与候选，缺少可运行的旧版时明确标注未验证修复前行为。

## 背景与三路根因分流

源自 [LangSmith Engine 工程闭环讨论](https://venturebeat.com/orchestration/langsmith-engine-closes-the-agent-debugging-loop-automatically-but-multi-model-enterprises-still-need-a-neutral-layer)：失败信号 → 中立证据 → 根因分类 → 候选修复 → 防回归 evaluator → 人类审批。文章里的生产准确率和产品能力主张应保留为厂商发布语境下的未独立验证信息；AI Agent 只迁移方法论，不迁移产品依赖。

复盘时保留能回读的输入、工具返回、实际交付结果和评分依据。工具调用各阶段的取证见 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)。同一个事件可以涉及多类问题。

| 排查方向 | 证据 | 下一步 |
| --- | --- | --- |
| A 执行缺陷 | 要求明确，解析、调用、上下文或状态交接违背要求 | 修复出错环节，用原失败输入和相邻合法输入验证 |
| B 规约缺口 | 实现符合已有文字，关键业务约束却未写明 | 先澄清标准。反复出现的纠错按 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) 评估是否适合推广 |
| C 评测器失准 | 自动判定与已核实结果冲突 | 固定输出，按 [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration) 校准断言或评分标准，防止为迎合误判改坏正常行为 |

## AI Agent 适配原则

个案修复、纳入回归集、修改默认规则和发布是不同决定。将检查留在能执行它的项目里，按目标系统的权限与审批要求分别处理。

## AI Agent 层级映射

本轮保留诊断证据，项目维护可执行检查，Wiki 记录可迁移的方法与范围。跨工具排查时优先使用能互相核对的输入、轨迹和终态，避免只剩某一厂商的总分。

## 失败信号类型

显式报错、异常轨迹、评价失败、负面反馈、越权行为或无法核实的交付物都可触发取证。先记录预期与实测差异，再判断责任环节。

### 评测器自检：工具成功，任务却失败了

[LangChain 工程自述（Vishnu Suresh、Tom Nguyen，2026-12-14）](https://www.langchain.com/blog/how-we-rebuilt-langsmith-chat-into-a-persistent-agent)介绍了 61 个贴近实际使用的评测任务。团队在固定后端快照上对比新旧版本，用轨迹判断核对行为、用代码检查实际改动；运行前先验证每题的检查器能接受正确答案、拒绝看似合理的错误答案。任务数量是该案例的规模，不是通用门槛。

以下故障来自原文；**检查方法为 Wiki 提炼**：

- **搜索成功，模型却没读到结果。** 结果过大，被替换成占位符，模型仍然作答。对同一条轨迹，检查器应接受“结果未进入模型可读上下文”，拒绝“搜索工具报错”。检查实际送入模型的内容，不能只看调用状态。
- **写入成功，文件却只有半份。** 输出在工具参数中途截断，解析器补齐语法后仍执行了写入。用完整与截断输入做对照：前者应回读到预期全文；后者不应改动原文件。仅验证参数可解析或写入返回成功，会放过内容丢失。

自检检验的是**评分标准能否区分对错**；前述成对回归检验的是**修复能否消除故障并保留合法行为**。前者不能替代后者。

### 从失败症状定位排查层

[Whitemon（2026-11-08），《Harness, Loop, Graph》](https://x.com/0xWhitemon/status/2119430401701621865) 用七种症状提示先查哪里。下表沿用文章的排查顺序，取证问题由本 Wiki 提炼。一次故障可能跨越多个层次，仅凭症状无法认定根因。

| 症状 | 先查哪里 | 需要核对哪些记录？ |
| --- | --- | --- |
| 1. 人要在聊天和终端间搬运结果 | Harness：工具 | 在现有授权内，工具能否返回所需数据？返回内容是否真的进入模型可读的上下文？ |
| 2. 重开会话又走旧路 | Harness：状态 | 上次失败的办法和证据是否写入记录？新会话是否读到了对应版本？ |
| 3. 声称完成，人却无法确认 | Loop：验收 | 哪个检查能拒绝错误结果？能否回读实际产物，而非只看到调用成功？ |
| 4. 同一错误反复消耗预算 | Loop：反馈与停止 | 相邻两轮的预期、实测结果和输入有什么变化？没有新证据时，什么条件会停止重试？ |
| 5. 每步都对，整体却慢 | Graph：依赖 | 时间线上哪一步在等？它究竟需要前一步的哪项产物？ |
| 6. 一处失败，全部重跑 | Graph：恢复 | 哪些已验收结果仍有效？变更实际影响了哪些下游输入？ |
| 7. 同类错误隔一段时间又出现 | 跨层：防回归 | 上次修复留下了什么检查？本次是否运行了它，能否检出这次变体？ |

按线索查 [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries) 的状态与权限、[loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow) 的反馈与退出、[subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) 的并行条件或 [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) 的局部恢复。

**再按证据决定修什么。** 例如，上一轮失败记录没有传给下一轮，就先查状态交接。若记录可见、输入未变却继续重试，先查停止条件。再按本页的三路分流判断是已有约束没执行、规约没说清，还是评测器误判。修复后用原失败用例和相邻合法用例一起验证。

## 根因分类与自动归因边界

### 1. 分层根因分类（衔接 MAST 实证分类学）

将单智能体运行层故障与多智能体协作故障分开标注，避免把架构或验证缺口笼统归罪于底层模型：
- [MAST v3 §3.1–3.4、表 2](https://arxiv.org/html/2503.13657v3) 从五个框架的 150 条轨迹提炼分类。扩展后的 MAST-Data 有七个框架的 1,642 条轨迹，由模型标注。表 2 的人机一致性针对留出样本，不能当成整个数据集的归因准确率。复盘可先区分系统设计、代理间失调和任务验证，14 种模式及标注范围见 [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes)。
- **[推论]** 再按轨迹查具体步骤。例如，信息是在提取时缺失，在上下文压缩时丢失，还是在交付时被截断？

### 2. 自动失败归因的实证边界（Who&When）

[Who&When v3 §3、表 1 与附录 C 表 5](https://arxiv.org/html/2505.00212v3) 覆盖 127 个系统。表 5 的四组任务数相加为 184，和系统数不同。表 1 用 GPT-4o 判定责任 Agent 和决定性错误步骤。按系统生成方式与是否提供任务答案真值组成的四种设置**等权平均**，全日志法的责任 Agent 准确率最高（53.5%），逐步法的步骤准确率最高（14.2%）。这两个数来自不同方法和不同指标，不能合成一个方法的联合命中率。

[Who&When Pro v2 §3.3–3.4、表 2](https://arxiv.org/html/2607.09996v2) 采用另一种取证方式。作者重放成功轨迹的前缀，在选定步骤注入错误并继续执行，只保留最终失败且通过筛选的轨迹，共 12,326 条。构造时知道注入点，和在自然故障中事后寻找根因的条件不同。

**[推论]** 可请模型缩小排查范围。修改上游规则前，仍需用实际输入输出、受控回放或人工复核验证责任步骤。

## Closeout 模板与参数化闭环裁决矩阵

```text
失败信号：
中立证据（Trace / 输入输出快照 / 6 步工具归因阶段）：
根因轨道（A 执行缺陷 | B 规约缺口/重复纠错 | C 评测器失准）：
最小修复：
成对防回归工件（x_fail [F->P] + x_neg [P->P] + 断言强度检查）：
影响层级：
是否需要 active-layer 修改：
是否需要用户审批：
```

**[推论]** 以下五项按场景选用。前两项用于修复，后三项分别关系到交付、重试和规则推广。

| 检查项 | 证据不足时如何处理 |
| --- | --- |
| 归因 `A_attr` | 把模型指认的步骤记为待证假设，补查相邻步骤的输入输出或做受控回放。 |
| 回归 `S_f2p` | 按上文逐项说明是否复现故障、保留合法行为、拦住已知错误补丁。缺哪项就限定哪项结论。 |
| 交付 `F_ext` | 只有自评或调用成功时，按 [agent-self-validation-loops](/concepts/agent-self-validation-loops) 补查实际产物，说明验证覆盖范围。 |
| 重试 `B_retry` | 预算耗尽、验证器不可用、持续同错且无新证据，或下一步需要授权时，停止相关操作并报告差异。 |
| 推广 `G_shadow` | 个案修好只说明这次修复有效。提升为默认规则前，按 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) 检查配对结果、受保护用例和成本。 |

## 边界

本页是概念页，不授权修改 active skills、memory、cron、MCP、profile、runtime config 或 AI Agent core。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- related: [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration), [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs)

## Related

- [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)：相邻但不同；该页关注“用户纠错 → 规则沉淀”，本页关注“失败 → regression artifact”。

