---
title: Agent Context Engineering
created: 2026-05-20
updated: 2026-12-26
type: concept
tags:
  - agent
  - llm
  - context-engineering
  - workflow
sources:
  - raw/articles/minimax-bunny-attention-efficiency-2026-12-26.md
  - https://x.com/Shijie_MiniMax/status/2135958034560291222
  - https://arxiv.org/html/2612.13801v1
  - raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md
  - raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md
  - raw/articles/machinelearningmastery-context-vs-memory-engineering-agentic-ai-systems-2026-07-03.md
  - raw/articles/machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11.md
  - raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md
  - raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md
  - concepts/llm-context-engineering-layer.md
  - concepts/hermes-context-engineering-design-priorities.md
  - https://aclanthology.org/2024.tacl-1.9.pdf
  - https://arxiv.org/abs/physics/0004057
  - https://papers.neurips.cc/paper/2223-extracting-relevant-structures-with-side-information.pdf
  - https://arxiv.org/pdf/2404.06654
  - https://arxiv.org/html/2410.02694v3
  - https://arxiv.org/html/2502.05167v3
  - https://arxiv.org/html/2611.04169v1
  - https://arxiv.org/html/2610.22067v1
  - https://arxiv.org/html/2606.29718v2
  - https://arxiv.org/html/2505.06120v1
  - https://arxiv.org/html/2602.07338v1
  - https://arxiv.org/html/2609.05882v1
status: stable
description: 说明如何按步骤选择 Agent 可见的指令、证据与状态，区分位置效应、同键冲突和多轮对话漂移，并保留决策与代码的来源。
aliases:
  - context-engineering-for-agents
  - Agent上下文工程
  - 智能体上下文装配
volatility: medium
review_by: 2027-02-07
verified_at: 2026-11-02
---

# Agent Context Engineering

## Summary

每一步先确认目标、权限、当前有效的决定和下一步所需的证据。把其余材料留在可回查的来源中。遇到长任务偏航时，先辨别证据缺失、旧版本冲突和模型沿用早期猜测这几种情况，再决定补检索、替换旧状态或重整对话。

章节路由：`Core principle` · `Sub-topics` · `Context rot and JIT defense` · `Context vs. memory engineering boundary` · `Provenance debt in generated code` · `Relationship to existing wiki` · `What not to promote blindly` · `Operating rules` · `Relations`

## Core principle

Agent 会把早期回答和工具结果反复用于后续决策。比如先提议 A、后批准 B，检索即使找到了 A 的原文，也可能把提议误作授权。装配前先问 **当前步骤需要哪些信息才能区分有效决定、历史记录和未确认的推测？**

## Sub-topics

按 [Agent 提示词的四个组成部分](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md) 和 [静态与动态上下文的区分](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md)，分两页讨论装配方法。

- [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples) 讨论系统指令、工具和示例，重点检查规则能否同时满足、工具能否选对、何时应停止。
- [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing) 讨论运行中增长的消息与状态，按负载选择转储、掩码、摘要或状态补丁，并检查原始证据是否可恢复。

## Context rot and JIT defense

上下文变长时，证据位置、干扰内容、问题难度和对话历史都可能变化。以下实验分别控制了其中一部分条件。

### 1. 序列位置退化与带边信息瓶颈

[Lost in the Middle，图 1、11](https://aclanthology.org/2024.tacl-1.9.pdf) 做了两种比较。多文档问答中，移动含答案文档的位置，多个受测模型在首尾表现较好、中段较差。开放域问答中，增加检索篇数仍能提高召回，阅读器准确率却较早趋于平稳。从 20 篇增加到 50 篇时，两款阅读器仍略有提升。

[信息瓶颈](https://arxiv.org/abs/physics/0004057) 讨论压缩时如何保留与目标有关的信息，[带边信息的扩展](https://papers.neurips.cc/paper/2223-extracting-relevant-structures-with-side-information.pdf) 还考虑如何抑制与无关变量的联系。这里借用其思路检查删减是否保住了决策依据，不能由此算出提示词的最佳长度或位置。

### 2. 非字面匹配有效窗口断崖与同键语义竞争

- **换任务。** [RULER，§1](https://arxiv.org/pdf/2404.06654) 将简单查找扩展到多跳追踪和聚合等任务。[HELMET，附录 E.1、图 8](https://arxiv.org/html/2410.02694v3) 中，合成检索任务与实际下游任务的相关性随测试设计而变。单条原文匹配通过后，还要测改写问题、跨段关联和实际输出。
- **换基线。** [NoLiMa，§4.3、表 3](https://arxiv.org/html/2502.05167v3) 尽量减少问题与证据的字面重叠。每个模型按题取三种短上下文下的最佳成绩再求平均，作为自身基线。32K 时，13 个模型中有 11 个得分低于各自基线的一半。论文另用超过基线 85% 的最长受测长度定义有效窗口，这个阈值仅供该基准比较。
- **换干扰项。** [Liu，图 1、表 3](https://arxiv.org/html/2611.04169v1) 固定长度和证据位置，Qwen2.5-1.5B 遇到与证据同格式的竞争陈述时，检索准确率远低于中性填充。另在不超过 2,048 Token 的实验中，五个小模型遇到同一键对应冲突值时损失更高。优先核对版本与有效期，避免把这个观察当成所有任务的长度规律。
- **区分预测与因果。** [LURCH，附录 G.2、表 7](https://arxiv.org/html/2610.22067v1) 估算长度或推理深度翻倍时的分数变化。两项估算分别覆盖 34% 和 60% 的问题，来自拟合模型，不能据此给二者的因果影响排序。[长程搜索实验，§3、图 4](https://arxiv.org/html/2606.29718v2) 在相同问题内按轨迹长度分组，较长组通常更常提前放弃或给出不确定的错误答案，也只支持相关性判断。

### 3. 多轮渐进对话漂移与自生成历史污染

- **分次披露需求。** [Laban 等，§3.3、§6.1、表 1–2](https://arxiv.org/html/2505.06120v1) 对 15 个模型、六项任务做模拟。需求分轮给出（Sharded）时，平均得分比一次给出完整需求（Full）相对低 39%。把片段从一开始就合并为单轮输入（Concat），平均得分为 Full 的 95.1%。该比例不能用作失败后重开会话的恢复率。另在两个模型、四项任务上，末轮重述（Recap）能减轻退化，整体仍落后于单轮对照。
- **补充事实。** [Liu 等，表 2](https://arxiv.org/html/2602.07338v1) 中，GPT-4o-mini 四项任务的平均分从 Sharded 的 53.6 升至加入 Mem0 后的 56.5。这个比较只覆盖一种模型与一种记忆配置，不能据此排除记忆缺失或断定意图失配是唯一原因。
- **替换助手回复。** [Li 等，§3.3–3.5、§4.2–4.3、图 5B](https://arxiv.org/html/2609.05882v1) 固定用户消息，分别替换中间某轮助手回复。分层抽取的 237 条退化轨迹中，151 条至少有一处替换后得分提高。二元任务子集有 76/157 条能由失败转为成功。这是逐处尝试后找到有效位置的比例。另在整体回放中，用短占位符替换全部中间回复，代码任务平均得分反而降低。

### AI Agent 的五条防腐原则

以下是工程建议，适用性应由目标任务验证。

1. **按需读取。** 在当前步骤的预算内加载指令、工具结果和证据。
2. **维护状态。** 区分已验证事实、推论、缺口与下一步。保留旧决定的出处和失效原因，避免新旧值并列为当前事实。
3. **按角色交接。** 执行者接收任务和已验证的前序证据。独立审查者接收待审对象与验收标准，避免预设结论（见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）。
4. **解释取舍。** 说明片段入选、淘汰及预算归属，具体顺序见 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)。
5. **按需重整对话（`R_reset`）。** 若助手反复沿用已被否定的假设，可汇总已确认规格、授权范围、已执行动作和未决问题，再尝试用新会话继续。先核实已有副作用，避免重复执行。

## Context vs. memory engineering boundary

`Context vs. Memory Engineering in Agentic AI Systems`（[machinelearningmastery-context-vs-memory-engineering-agentic-ai-systems-2026-07-03](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/machinelearningmastery-context-vs-memory-engineering-agentic-ai-systems-2026-07-03.md)）明确了核心分工：**memory 决定可取信息集合，context assembly 决定本轮模型真正看到什么、放在哪里、占多少预算**。`memory`、`skills`、`wiki` 与 `session/project state` 的长期载体归属与晋升门禁由 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 唯一主维护，本页只保留装配阶段的三条边界：

1. 按当前步骤的预算和证据缺口确定检索量，检索召回和最终回答质量分别验收。
2. 保持指令层级，测试关键证据在不同位置的表现。位置本身不能赋予指令权限。
3. [machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11.md) 建议分开处理当前状态、稳定事实、历史事件与可复用规程。历史回查可保留旧版本，判断现状时先核实哪条记录仍有效。

### Agent-maintained context assets

[towardsdatascience-context-engineering-data-scientists-2026-08-30](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md) 建议将配置文件、偏好和 JSON / Python / Notebook / HTML 交付物视为可检查、可版本化的外部上下文资产按需读取，而非把模型原生 memory 当唯一长期载体。

`[推论]` 用户明确指出低风险、精确且可逆的上下文缺口时，Agent 可生成并应用窄 diff，再用原案例与邻近反例验证；未经授权的宽范围修改、权限/凭据边界与无人监管的运行时自修改仍严格禁止。

### 压缩后能否恢复已经改变的决定？

[MiniMax Bunny 案例](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/minimax-bunny-attention-efficiency-2026-12-26.md) 的[技术报告，表 6、附录 B.4](https://arxiv.org/html/2612.13801v1) 从 BEAM 的 1M 档选取 8 段对话、144 个问题。M3.1-Flash 在 60% 窗口触发压缩的同一回放轨迹上，仅在回放后的问答阶段关闭原文检索，均分由 0.65 降至 0.47。这支持单独测试回查能力，不能确定通用压缩阈值。

[推论] 摘要记录进度，状态记录区分提议、已决定、已否决、有效约束和待答问题，原文保留可回查的依据。可用“先提议 A，随后否决 A，最终批准 B”做回归测试：压缩后不仅要答出 B，还应能定位否决 A 的上下文。若只能找到早期提议，先核实，不把它当作授权。

## Provenance debt in generated code

The New Stack 对 Codeplain 的报道（[thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md)）指出了 **provenance debt（出处债务）**：AI 生成代码经连续手工补丁后，实现与背后的需求、约束、spec 和验收证据脱节；后续 Agent 只能从代码反推意图，易把临时修补误判为设计不变量。

AI Agent 的对应规则：
- 优先保留“为什么改”的来源（spec、acceptance criteria、ADR、测试或审查记录）；行为逻辑变更先对齐契约再派生代码 diff。
- 只剩实现代码而缺乏来源上下文时，后续 Agent 须将意图判断显式标为推论，通过测试、文档或用户确认补齐事实源，不将外部“全量重生代码”主张当作默认授权。

## Relationship to existing wiki

- [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)：讲 RAG 与 prompt 之间的检索、重排与句子级保真裁剪层；本页讲 Agent 多步执行中各上下文面的即时装配与漂移防御。
- [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities) 维护预算、排序、压缩和历史衰减的优先级与评估方法。
- [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)：把上下文原则落实为单屏装配清单、运行门禁与漂移修复动作。
- [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)：定义跨职责组合路由；[hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)：定义长期内容归属边界。
- [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)：主维护类型化工具与输出契约；[ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management)：聚焦编码场景工具输出与中间载荷预算。
- [agent-development-lifecycle](/concepts/agent-development-lifecycle)、[subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)、[codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering)：分别衔接生命周期治理、子代理最小交接与工作流分层。

## What not to promote blindly

- 不把 CoT、ReAct、Reflexion 固化为所有任务的默认执行路径；不因强调上下文工程就扩大默认窗口或默认注入更多历史。
- 不因强调记忆工程就向长期 memory 倾倒外部方法论或会话轨迹；不把外部文章的经验阈值、模板或 Few-shot 直接写入全局常驻指令。
- 不把“每个微任务一个 Skill”设为默认拓扑；拆分须实际降低当前可见噪声并保持清晰 owner 与验证边界。
- 不把“上下文退化”当成排他性根因；工具、权限、数据、模型与实现缺陷仍需独立排查；工具接口治理以 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 为准。
- 不把个人无人监管自修改做法推广为默认机制；任何跨层或运行时修改均需显式授权、diff 核验与回滚路径。

## Operating rules

排查一次偏航时，用同一任务依次改变证据位置、替换有冲突的记录、重新整理需求。对照下一步选取的动作、引用的有效版本、最终验收结果与成本。若关键证据本就缺失，先补证据。执行清单见 [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)。

## Relations

- depends_on: [llm-context-engineering-layer](/concepts/llm-context-engineering-layer), [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)
- related: [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [agent-development-lifecycle](/concepts/agent-development-lifecycle), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)

