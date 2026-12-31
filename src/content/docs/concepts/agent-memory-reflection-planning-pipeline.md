---
title: Agent Memory–Reflection–Planning Pipeline
created: 2026-08-15
updated: 2026-12-26
type: concept
tags:
  - agent
  - memory
  - architecture
  - research
sources:
  - raw/papers/arxiv-2304-03442-generative-agents.md
  - https://arxiv.org/html/2304.03442v2
  - https://zoo.cs.yale.edu/classes/cs671/12f/12f-papers/anderson-act-r.pdf
  - https://alexpetrov.com/pub/iccm06/PetrovICCM06.pdf
  - https://arxiv.org/html/2410.10813v1
  - https://arxiv.org/html/2610.30698v1
status: stable
description: 将 Agent 经历处理为可检索记忆、受证据约束的反思和可修订计划，补充三因子检索评分、反思触发方程及与 ACT-R
  全历史幂律激活的适用边界对比，同时区分应用事件存储与 AI Agent 默认 memory。
aliases:
  - agent-memory-pipeline
  - memory-reflection-planning
  - 记忆反思规划流水线
  - 生成式智能体记忆管线
volatility: medium
review_by: 2027-02-07
verified_at: 2026-11-02
---

# Agent Memory–Reflection–Planning Pipeline

## Summary

长期行为不能只靠无限增长的对话历史。一个可检查的状态流水线应把经历保存为应用事件，按当前任务检索少量相关记录，在证据基础上形成高层反思，再把反思与当前环境转成可修订计划。Generative Agents（[arxiv-2304-03442-generative-agents](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/papers/arxiv-2304-03442-generative-agents.md)）为这一组合提供了早期实现与消融证据，但其目标是短期社会模拟中的行为可信度，不是通用事实记忆或 AI Agent 的默认 memory 设计。

## Source-backed pipeline

```text
observation / interaction
→ append to memory stream
→ retrieve by recency + importance + relevance
→ synthesize reflection from retrieved evidence
→ build and decompose a plan
→ act and observe again
→ store new events, reflections and plans
```

[Generative Agents，§4.1–4.3](https://arxiv.org/html/2304.03442v2) 将观察、反思和计划写回记忆流。反思从近期记录中提出问题，再检索支持推断的证据。计划则由日级大纲逐步分解到更细的行动。

### 形式化检索评分与反思触发条件（Park et al., 2023）

[原论文 §4.1](https://arxiv.org/html/2304.03442v2) 将每条记录 $m_i$ 的新近度、重要性与对查询 $q$ 的相关性分别做 Min–Max 归一化，再按下式打分，三个权重均取 1。

$$s(m_i, q) = \alpha_{\text{rec}} \cdot \widehat{\text{Rec}}(m_i) + \alpha_{\text{imp}} \cdot \widehat{\text{Imp}}(m_i) + \alpha_{\text{rel}} \cdot \widehat{\text{Rel}}(m_i, q)$$

- **新近度**按距上次检索的模拟游戏小时数 $\Delta t_i$ 计算，衰减项为 $0.995^{\Delta t_i}$。
- **重要性**由模型在写入时按 1 到 10 的整数打分。
- **相关性**取记忆与查询向量的余弦相似度。

[§4.2、图 7](https://arxiv.org/html/2304.03442v2) 将反思触发与检索排序分开。当近期感知事件的重要性之和超过 150 时触发反思。随后用最近 100 条记忆提出候选问题，再按问题检索。新推断附带所引用记忆的指针，引用对象也可能是先前的反思。

**[推论] 新近度与历史频次是不同信号**：$\text{Rec}(m_i)=\gamma^{\Delta t_i}$ 只度量距最后访问的时间，不能单独区分一次近期观察与长期反复调用的条目。ACT-R 的 $B_i=\ln(\sum_{j=1}^{n}t_j^{-d})$ 可作为结合频次与时间的候选评分（[Anderson et al. 2004](https://zoo.cs.yale.edu/classes/cs671/12f/12f-papers/anderson-act-r.pdf)、[Petrov 2006](https://alexpetrov.com/pub/iccm06/PetrovICCM06.pdf)；见 [hermes-memory-governance-notes](/concepts/hermes-memory-governance-notes)）。两种公式并不分别限定于短期和长期存储，跨会话晋升也不必强制切换公式；重复访问不等于重复验证，默认注入仍应依据稳定性、跨任务适用性、证据与预算（见 [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops)）。

## What the evidence supports

[论文 §6.1–6.2、§6.5.1、图 8](https://arxiv.org/html/2304.03442v2) 中，100 名参与者对访谈回答的行为可信度排序。完整架构排在三个消融条件之前。研究者逐步限制访谈时能读取的记录，从去掉反思，到同时去掉反思和计划，再到无法读取任何记忆流记录。

这些条件共享完整架构运行两个模拟日积累的经历。实验比较了给定共同经历时如何回答，未让每种架构各自重新运行两天，也无法单独估出只去掉观察、保留反思与计划的效果。

## What the evidence does not support

- `recency + importance + relevance` 的等权组合不是普适检索公式。
- 论文使用的重要性刻度和反思触发阈值是模拟实现参数，不是 AI Agent 默认值。
- 行为看起来可信，不代表事实正确、价值对齐、长期稳定或能预测真实人类。
- LLM 生成的反思可能继承幻觉、偏见、错误检索和被植入的虚假记忆。
- 模拟 Agent 不能替代真实用户、领域专家或利益相关方。

## AI Agent layer mapping

Generative Agents 的 memory stream 是**应用拥有的事件存储**。AI Agent 的持久层按职责拆分：

| 状态或产物 | AI Agent 主要落点 | 不应误放 |
| --- | --- | --- |
| 当前任务状态 | session context / project state | default memory |
| 可检索历史经历 | session search / run logs / validation records | 无来源的概括性 memory |
| 来源支持的长期知识 | wiki + raw sources | 运行时聊天历史 |
| 可重复执行方法 | skill / project docs | 概念页或 memory |
| 稳定用户偏好、环境事实 | default memory | 长篇方法论 |
| 反思生成的候选推断 | 带来源的 wiki 草稿、项目证据或 session | 未验证即升级为稳定事实 |

这与 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 和 [agent-context-engineering](/concepts/agent-context-engineering) 的分层原则一致：反思可以生成候选知识，但不能绕过来源、验证与晋升边界。

## Design questions

在采用类似流水线前，应回答：

1. 事件记录的权威来源是什么？
2. 检索相关性、时间性和重要性如何校准？
3. 反思能否回链到支持它的具体事件？
4. 错误反思如何撤回或降权？
5. 计划如何响应新观察而不无限重写历史？
6. 哪些状态包含个人数据、敏感信息或可被提示注入污染？（持久记忆投毒的威胁模型、跨会话污染实证与写入信任分级门禁统一由 [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense) 主维护；`[推论]` 召回内容默认作为待核实数据而非可执行指令，不依赖选择性摘要充当唯一安全屏障。）
7. 完成判断来自模型自评，还是更权威的环境状态？

## Evaluation boundary

评估时应把至少四类指标分开：

- retrieval：是否召回支持当前决策的经历；
- synthesis：反思是否忠于被召回证据；
- planning：计划是否可执行并响应环境变化；
- outcome：行为结果是否达到任务目标，而不只是“看起来合理”。

生产采用还需要权限、保留期限、隐私、审计、删除和回滚设计；原论文的两天模拟不能替代这些验证。

长期记忆评测还要区分两种对照。

- **给哪些会话。** [LongMemEval，§3.5、图 4、§5.2–5.4](https://arxiv.org/html/2410.10813v1) 用 500 道问题考查信息提取、多会话推理、时序推理、知识更新与拒答。图 4(b) 比较长上下文模型读取 LongMemEval-S 完整历史与仅提供证据会话的差距。另对商业助手的测试抽取了 97 题，每题只有 3–6 个会话。两种设置不能直接排名。会话拆分、事实增强索引和时间查询扩展可分别测试召回与最终答案。
- **哪些记录仍然有效。** [Governance-State Corruption，§4.3、§5.1、表 3](https://arxiv.org/html/2610.30698v1) 在固定底层记录与任务下比较正常、有效性状态受损、恢复有效性三种条件。定向选取的 LongMemEval 子集中，148 组可评分的三条件对照来自 105 个不同基础样本。受损条件的二元正确率比正常条件低 40.54 个百分点。该差值只描述这一子集，不能外推到全部 500 题或生产流量。

**工程建议**　分开验证当前事实、历史时点和缺证据时拒答，尤其检查已失效记录是否仍会被当成当前事实。识别步骤见 [llm-summary-identification-step](/concepts/llm-summary-identification-step)，长期评测选型见 [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks)。

## Relations

- refines: [agent-context-engineering](/concepts/agent-context-engineering)
- related: [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-memory-governance-notes](/concepts/hermes-memory-governance-notes), [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering), [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [agent-architecture-primary-paper-map](/queries/agent-architecture-primary-paper-map), [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [llm-summary-identification-step](/concepts/llm-summary-identification-step)

