---
title: Agent Context Engineering
created: 2026-05-20
updated: 2026-12-02
type: concept
tags:
  - agent
  - llm
  - context-engineering
  - workflow
sources:
  - raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md
  - raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md
  - raw/articles/machinelearningmastery-context-vs-memory-engineering-agentic-ai-systems-2026-07-03.md
  - raw/articles/machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11.md
  - raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md
  - raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md
  - concepts/llm-context-engineering-layer.md
  - concepts/hermes-context-engineering-design-priorities.md
  - https://arxiv.org/abs/2307.03172
  - https://aclanthology.org/2024.tacl-1.9/
  - https://arxiv.org/abs/physics/0004057
  - docs:http://papers.neurips.cc/paper/2223-extracting-relevant-structures-with-side-information.pdf
  - https://arxiv.org/pdf/2404.06654
  - https://arxiv.org/html/2410.02694v3
  - https://arxiv.org/html/2502.05167v3
  - https://www.trychroma.com/research/context-rot
  - https://arxiv.org/html/2510.05381v1
  - https://arxiv.org/html/2611.04169v1
  - https://arxiv.org/html/2610.22067v1
  - https://arxiv.org/html/2606.29718v2
  - https://arxiv.org/html/2505.06120v1
  - https://arxiv.org/html/2602.07338v1
  - https://arxiv.org/html/2609.05882v1
  - https://arxiv.org/html/2605.10481v1
status: stable
description: 定义 Agent
  执行过程中的上下文装配总原则：最小可见信息、有效窗口竞争稀释与多轮会话漂移防御、上下文与记忆工程边界及出处债务；静态上下文面与历史状态加工见两个子页。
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

可靠 Agent 的核心是“上下文工程”而非“修辞学”：通过即时装配（Just-in-time）系统指令、明确工具边界、精选 Few-shot 示例并动态裁剪消息历史，严格控制模型每一步的可见信息，从而避免上下文腐败（Context Rot）与多步执行偏航。

这页综合 [machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md)、[machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md) 与 [towardsdatascience-context-engineering-data-scientists-2026-08-30](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md) 等来源对 AI Agent 的可迁移原则，并整合 2024–2026 年关于非字面匹配有效窗口、同键语义竞争与多轮会话漂移的一手实证。

它补充 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer) 与 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)：前者讲 RAG 与 prompt 之间的上下文层，后者维护预算、排序、压缩优先级与四参数评估模型；本页聚焦 Agent 执行过程中 system prompt、tools、examples、message history/state 的即时选择、裁剪与隔离。

章节路由：`Core principle` · `Sub-topics` · `Context rot and JIT defense` · `Context vs. memory engineering boundary` · `Provenance debt in generated code` · `Relationship to existing wiki` · `What not to promote blindly` · `Operating rules` · `Relations`

## Core principle

Agent prompt engineering 不是把一次性聊天 prompt 写得更漂亮，而是设计一个会反复运行的上下文装配系统。

聊天 prompt 的失败通常会马上暴露，用户下一轮可以纠正；Agent 的失败会在多步任务中延迟显现：早期歧义、过宽工具、错误历史、冗余检索和过期状态会被后续步骤当成事实继续使用，最后表现为工具选择漂移、目标偏航、重复操作或看似合理但不可信的交付物。

因此 Agent 的默认问题应从“我该怎么措辞”改成：

> 模型在当前步骤需要看到哪些最小、最高密度、最可信的信息，才能做对下一步？

## Sub-topics

上下文面按“静态装配”与“随执行增长”拆成两个子页；本页保留总原则、防腐因果机制和边界。

- [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples)：system prompt、tools、examples 三个静态面。结论：prompt 是需要验证多条规则能否同时满足的操作简报，工具面要窄并写明反向边界，示例展示动作边界而非注入长推理轨迹；工具“已安装”不等于模型“会选、会用”。
- [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing)：消息历史、运行状态、子代理交接与专用模型加工。结论：转储控制输入尖峰、观察掩码裁剪工具冗余日志、摘要与状态折叠处理多轮累积，不可互换；长程任务让“不可变契约 + 经校验状态 + 最新观察”成为最小输入，完整轨迹留在外部证据层；压缩须可恢复且按总成本验收。

## Context rot and JIT defense

Context rot 不是单纯 token 不够，而是上下文有效信噪比随位置、语义竞争、推理深度与多轮交互历史非线性劣化。以下分位置、竞争和对话历史三方面讨论实验结果与工程推论：

### 1. 序列位置退化与带边信息瓶颈

- **U 型序列位置效应（Lost in the Middle）**：Nelson F. Liu 等（2023/2024，*TACL*，[arXiv:2307.03172](https://arxiv.org/abs/2307.03172)、[ACL Anthology 2024.tacl-1.9](https://aclanthology.org/2024.tacl-1.9/)）证明语言模型对长上下文的利用呈显著 **U 型位置曲线**——证据位于首端（primacy）或末端（recency）时准确率最高，埋入中段则显著劣化；开放域问答中阅读器准确率远在检索器召回饱和前就见顶回落。
- **信息瓶颈率失真权衡（Information Bottleneck）**：Tishby、Pereira 与 Bialek（1999，[arXiv:physics/0004057](https://arxiv.org/abs/physics/0004057)）及带边信息扩展（Chechik & Tishby，*NeurIPS* 2002，[PDF](http://papers.neurips.cc/paper/2223-extracting-relevant-structures-with-side-information.pdf)）将压缩表示为极小化泛函：
  $$\min_{p(t\mid x)}\; I(X; T) - \beta^{+} I(T; Y^{+}) + \beta^{-} I(T; Y^{-})$$
  `[推论]` 上下文装配的目标不是塞入更多原文以增大 $I(X; T)$，而是在压低输入复杂度 $I(X; T)$ 并抑制过期/无关干扰互信息 $I(T; Y^{-})$ 的同时，最大化对下一步动作与验收判断的充分性 $I(T; Y^{+})$。

### 2. 非字面匹配有效窗口断崖与同键语义竞争

- **去字面重叠后的有效窗口收缩（$W_{\text{eff}} \ll W_{\max}$）**：[RULER（Hsieh et al., COLM 2024, arXiv:2404.06654v3）](https://arxiv.org/pdf/2404.06654) 测得 17 个宣称支持 $\ge 32\text{K}$ 的模型仅半数在 32K 达标；[HELMET（Yen et al., ICLR 2025, arXiv:2410.02694v3）](https://arxiv.org/html/2410.02694v3) 证明传统单针检索（NIAH）近 `100%` 饱和但与真实重排及带引用生成相关性弱。
- **非字面推理断崖**：[NoLiMa（Modarressi et al., ICML 2025, arXiv:2502.05167v3）](https://arxiv.org/html/2502.05167v3) 移除问题与证据的字面词汇重叠（ROUGE-1 仅 `0.069`）后，13 个宣称 $\ge 128\text{K}$ 的主流模型中有 **11 个在 32K 跌破基线一半**（保持基线 `85%` 的有效窗口：`GPT-4o` 仅 `8K` 且单条字面干扰项即压至 `1K`，`GPT-4.1` 为 `16K`；NoLiMa-Hard 32K 下 `o1` 降至 `31.1%`、`o3-mini` 降至 `18.9%`、`DeepSeek-R1-DL-70B` 降至 `20.7%`）。

- **语义竞争稀释而非单纯可见长度**：[Chroma Context Rot（Hong et al., 2025）](https://www.trychroma.com/research/context-rot) 证实连贯语料比打乱语料更伤表现（Claude 4 倾向保守拒答，GPT 系列倾向高置信幻觉，约 `300` Token 聚焦输入优于全量 `~113K` LongMemEval）。
- **竞争与推理深度分离检验**：针对 [Du et al.（2025, arXiv:2510.05381v1）](https://arxiv.org/html/2510.05381v1) 的掩码长度实验，[Liu（2026-11, arXiv:2611.04169v1）](https://arxiv.org/html/2611.04169v1) 在小型开放模型的检索实验中发现，Qwen2.5-1.5B 的可见中性填充至 32K 时损耗近零（准确率 `0.97–1.00`），人为注意力掩码制造了位置空洞伪影（误伤 `46` 分），换成与证据同格式的干扰项后，准确率降至 `0.11–0.21`；同键冲突进一步放大损失，跨试验可用**分配给证据的注意力质量**估计稀释程度 $\log(1/a^*)$（解释 `35%–58%` 损失方差 vs. 长度对数 `2%–8%`）；[LURCH（Qin et al., 2026-10, arXiv:2610.22067v1）](https://arxiv.org/html/2610.22067v1) 则证明推理深度翻倍惩罚（`-2.70` pp）大于长度翻倍（`-2.13` pp），长程搜索实验也观察到模型未耗尽窗口便放弃，且控制问题难度后，提前终止率仍与上下文长度正相关（[Wang et al., 2026-08, arXiv:2606.29718v2](https://arxiv.org/html/2606.29718v2)）。

### 3. 多轮渐进对话漂移与自生成历史污染

- **多轮分片引发不可靠性倍增**：[Laban et al.（*Lost in Conversation*, ICLR 2026, arXiv:2505.06120v1）](https://arxiv.org/html/2505.06120v1) 在 15 个模型、20 万余次会话中发现，将单轮完整需求拆为多轮渐进交互后，6 类非可分解任务平均性能下跌 **`39%`**，不可靠性 $U_{10}^{90}$ 飙升 **`+112%`**；根源是前 `20%` 轮次过早生成方案引发错误锚定与 `20%–300%` 回复膨胀，而将多轮需求合并为单轮重开（`Concat`）可恢复 `95.1%` 基线（逐段翻译等可分解任务无退化）。
- **外部记忆救不了污染轨迹**：[Liu et al.（2026-02, arXiv:2602.07338v1）](https://arxiv.org/html/2602.07338v1) 证实 `GPT-5.2`（`92.7% → 48.5%`）与 `DeepSeek-v3.2-Thinking`（`94.7% → 60.8%`）同样坍塌，且挂接 Mem0 向量记忆仅微升 `+2.9` pp（本质是高条件熵下的意图失配而非事实遗忘）。
- **自生成历史的轮次选择性污染**：[Li et al.（2026-09, arXiv:2609.05882v1）](https://arxiv.org/html/2609.05882v1) 证明模型自生成的历史回复具有轮次选择性因果污染（`63.7%` 退化轨迹存在单轮编辑增益、其中二元任务有 `48.4%` 可由失败逆转为成功，但一刀切删光全部助手历史在代码任务上反降 `-0.133`）；在多代理轨迹的离线回放中，状态迁移级校验将 `AgentLeak` 内部隐私暴露率从 `68.8%` 压至 `4.6%`（[Li et al., 2026-05, arXiv:2605.10481v1](https://arxiv.org/html/2605.10481v1)）。

### AI Agent 的五条防腐原则

1. **Just-in-time over pre-loaded**：需要时再按预算读取 wiki、文件、日志或工具输出，不把“可能有用”的材料预先塞进默认上下文。
2. **State card over raw transcript**：长程任务维护区分“已验证事实、推论、待验证缺口与下一步”的结构化状态卡，并将已失效的同键旧状态移出窗口以避免注意力竞争。
3. **Role-aware shared context for subagents**：接续型 worker 接收有界任务、契约与已验证前序证据；独立 reviewer / researcher 仅接收冻结对象与验收标准而不继承父级推理结论（与 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) 一致）。
4. **Explainable context selection**：能够解释片段入选、淘汰及预算归属（对齐 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities) 的 budget → ranking → compression 顺序）。
5. **`[推论]` Specification-converged session reset（`R_reset`）**：当非可分解任务遭遇多轮需求变更与早期错误锚定时，不靠叠加外部 RAG 修补污染会话，而是将已确认规格与已验证事实合并为单份干净契约投入新会话。

## Context vs. memory engineering boundary

`Context vs. Memory Engineering in Agentic AI Systems`（[machinelearningmastery-context-vs-memory-engineering-agentic-ai-systems-2026-07-03](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/machinelearningmastery-context-vs-memory-engineering-agentic-ai-systems-2026-07-03.md)）明确了核心分工：**memory 决定可取信息集合，context assembly 决定本轮模型真正看到什么、放在哪里、占多少预算**。`memory`、`skills`、`wiki` 与 `session/project state` 的长期载体归属与晋升门禁由 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 唯一主维护，本页只保留装配阶段的三条边界：

1. **预算先于检索**：检索注入规模须先服从当前步骤的上下文预算配额，防止召回扩张越过阅读器有效窗口而触发准确率回落（[Liu et al., 2024](https://arxiv.org/abs/2307.03172)；[NoLiMa, 2025](https://arxiv.org/html/2502.05167v3)）。
2. **位置与去竞争是质量的一部分**：受 U 型位置曲线（[Lost in the Middle](https://aclanthology.org/2024.tacl-1.9/)）与同键竞争定律（[Liu, 2026](https://arxiv.org/html/2611.04169v1)）双重约束，不可违反硬边界置于首部，当前指令与最新观察靠近生成尾部，同键旧版本不再并列驻留。
3. **检索前先按证据性质分层**：[machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11.md) 指出当前状态、稳定事实、历史事件与可复用规程应先分入不同候选池再裁决是否入窗；历史事件不等于当前有效事实，单次成功经验也不自动晋升进常驻提示词或 skill。

低成本、可逆且能立即验证的局部上下文改进可在既有 owner 内窄幅落地；默认门禁、运行时、权限或无人监管自修改仍需更强证据、明确授权与回滚。

### Agent-maintained context assets

[towardsdatascience-context-engineering-data-scientists-2026-08-30](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md) 建议将配置文件、偏好和 JSON / Python / Notebook / HTML 交付物视为可检查、可版本化的外部上下文资产按需读取，而非把模型原生 memory 当唯一长期载体。

`[推论]` 用户明确指出低风险、精确且可逆的上下文缺口时，Agent 可生成并应用窄 diff，再用原案例与邻近反例验证；未经授权的宽范围修改、权限/凭据边界与无人监管的运行时自修改仍严格禁止。

## Provenance debt in generated code

The New Stack 对 Codeplain 的报道（[thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26](https://github.com/on195594/wiki/blob/e1fffe6d45668cfdf9ccecb028cac8c2f6d2cbb6/raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md)）指出了 **provenance debt（出处债务）**：AI 生成代码经连续手工补丁后，实现与背后的需求、约束、spec 和验收证据脱节；后续 Agent 只能从代码反推意图，易把临时修补误判为设计不变量。

AI Agent 的对应规则：
- 优先保留“为什么改”的来源（spec、acceptance criteria、ADR、测试或审查记录）；行为逻辑变更先对齐契约再派生代码 diff。
- 只剩实现代码而缺乏来源上下文时，后续 Agent 须将意图判断显式标为推论，通过测试、文档或用户确认补齐事实源，不将外部“全量重生代码”主张当作默认授权。

## Relationship to existing wiki

- [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)：讲 RAG 与 prompt 之间的检索、重排与句子级保真裁剪层；本页讲 Agent 多步执行中各上下文面的即时装配与漂移防御。
- [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)：主维护 budget、ranking、compression、history decay 优先级与四参数评估模型；本页解释支撑该顺序的退化因果链。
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

- 执行前先定义当前步骤所需的最小上下文再按需读取材料；多模式项目用短模式声明配不可省略的硬边界。
- 长程状态密集型任务以“不可变契约 + 经校验当前状态 + 最新观察”作为最小输入，完整轨迹留存外部证据层按指针回读。
- 多轮需求反复变更并出现早期错误锁定时，收敛已确认规格后重开干净会话（`R_reset`），不用追加对话硬修。
- 优先收窄可见工具面再打磨描述；行为示例聚焦澄清、停止、报错恢复与验证。
- 子代理按角色最小交接（worker 传有界已验证证据，独立 reviewer / researcher 仅传冻结对象与验收契约）。

## Relations

- depends_on: [llm-context-engineering-layer](/concepts/llm-context-engineering-layer), [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)
- related: [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [agent-development-lifecycle](/concepts/agent-development-lifecycle), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)

