---
title: AI Agent Context Layer Operating Rules
created: 2026-04-29
updated: 2026-12-01
type: concept
tags:
  - agent
  - lifeos
  - context-engineering
  - knowledge-base
  - workflow
  - governance
  - project
sources:
  - raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md
  - raw/articles/machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11.md
  - raw/papers/arxiv-2608-26263-skill-state.md
  - concepts/agent-context-engineering.md
  - concepts/hermes-context-engineering-design-priorities.md
  - concepts/hermes-layer-routing-decision-checklist.md
  - concepts/hermes-memory-skills-wiki-boundaries.md
  - docs:https://hermes-agent.nousresearch.com/docs
  - raw/articles/anthropic-components-of-agent-memory-2026-11-07.md
  - https://arxiv.org/abs/2310.08560
  - https://arxiv.org/html/2505.06120v1
  - https://arxiv.org/html/2607.19257v1
  - https://arxiv.org/html/2508.21433v3
  - https://arxiv.org/html/2611.34147v1
status: stable
description: 定义 AI Agent
  上下文层在检索、压缩、路由与执行前装配中的操作规则，结合虚拟上下文分页、五项反熵运行时门禁与关键事实保留探针治理会话工作集、长程状态投影与子代理有界交接。
aliases:
  - context-layer-rules
  - agent-context-layer-operating-rules
  - 上下文层装配操作规则
  - 虚拟上下文分页与事实保留
volatility: medium
review_by: 2027-02-07
verified_at: 2026-11-02
---

# AI Agent Context Layer Operating Rules

## Summary
这页将 [machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md) 与 [agent-context-engineering](/concepts/agent-context-engineering)（静态面见 [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples)，动态面见 [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing)）收敛为一套执行前上下文装配规则：在资产归属已经确定后，决定本轮加载什么、裁剪什么、如何维护长程任务状态与何时干净重开会话。内容应进入 memory、skill、wiki 还是 session 由 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 唯一主维护；跨职责组合路由由 [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist) 主维护。

核心前提是：上下文窗口不是资料档案馆，而是每轮推理的高速工作内存；wiki、文件、日志与外部项目状态承担长期持久化角色，当前 session 只承载本步决策所需的最小高信噪比工作集。

## Goal
让 AI Agent 在长期使用中避免三类退化：
- 上下文污染：临时状态、同键旧值、有损长摘要、过期工具输出和早期错误推理驻留窗口并稀释注意力
- 层间串味：公共 Wiki 混入私有执行状态或宿主专属执行契约、skill 写成百科、memory 变成任务流水账
- 长任务漂移：任务推进依赖多轮渐进聊天回放，触发早期错误锁定与意图偏航

## Core principles
### 1. Context window is RAM, not archive
上下文窗口快、贵且有效遵循容量远小于标称上限，只放当前步骤需要的高信号内容；wiki、文件、数据库和 raw source 作为外存按需显式取回。这与 Charles Packer 等在 [《MemGPT: Towards LLMs as Operating Systems》（arXiv:2310.08560）](https://arxiv.org/abs/2310.08560) 中提出的**虚拟上下文管理**一致：以主存（`Main Context`）承载系统契约、当前状态与最新观察，以外存（`Recall / Archival Storage`）承载完整历史与知识库并显式换入/换出。

### 2. Static and dynamic context must be separated
系统规则、窄工具 Schema、固定边界属于静态前缀层（尽量稳定紧凑以保护前缀缓存并减少同时遵循多条规则的负担）；当前目标、经校验状态、检索切片与最新观察属于动态尾部层（尽量小而准，淘汰同键旧值）。

### 3. History requires compression and decay
历史不是越全越好。旧错误、冗长工具输出与已关闭分支会造成上下文污染，应按任务负载采用入窗前瘦身、观察掩码、状态卡投影或写回外部长期载体。

### 4. Retrieval is a budget decision
检索命中不等于应该注入 prompt。每个候选片段都要按相关性、可信度、相对已选集合的去重新颖度和 token 成本裁决。

### 5. Context quality must be testable
不能只看单轮回复是否流畅。压缩、服务端 Compaction 和状态更新后，必须用确定性探针检查目标、硬禁令、输出格式、附加工具、已改对象和下一步是否完整保留。

### 6. Long-horizon execution state is a validated projection, not a rolling recap
[arxiv-2608-26263-skill-state](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/papers/arxiv-2608-26263-skill-state.md) 为长程程序性任务确立了强约束：下一步默认只消费不可变契约、经校验当前状态和最新观察；模型只提议增量状态 patch，确定性宿主拥有 Schema、merge、删除、版本与回滚语义，完整历史留作外部审计与恢复证据。在动态未知 Schema、延迟相关线索、审计溯源型任务、并发写状态或低可靠结构化输出模型上，跳过纯状态替换并采用混合检索模式。

## Context assembly by source

### 1. Current session
只保留当前目标、必要假设、最新工具观察和尚未收敛的工作集；已解决分支、同键旧状态与过期工具输出及时移出。

### 2. Memory
只注入与当前任务相关的短小稳定约束（资格由 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 裁决）；默认可见不等于全部相关，不以旧环境记忆替代实时核验。

### 3. Skill
只按需加载匹配当前操作的程序性资产及其触发、边界与验证步骤，不把整个 skill 库常驻在静态前缀中。

### 4. Wiki and raw
按问题范围检索少量正式页面或段落，先执行 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 的 Freshness Gate；仅在需核对原始措辞、证据范围或缺口时才回读 raw。

### 5. Project state
长任务的当前状态是聊天历史之外的经校验投影，保留：当前目标与不可变契约版本、已确认决策与已验证事实的证据指针、未决问题与下一步、状态版本与最近回滚点，以及相关文件、skill 与 Wiki 指针。

### 6. Cron and logs
周期触发任务每次以自包含输入装配稳定方法、必要状态与本轮输入；运行日志仅在与当前诊断直接相关时裁剪入窗（路由见 [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)）。

### 7. Subagent
子任务适合独立完成且能返回有界结果时，用 subagent 隔离细节。主 agent 保留目标、约束、决策权和验证责任；subagent 返回结论、证据指针、风险和未决点，而不是完整过程。

生命周期复杂度规则见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)：默认把 subagent 当作一次性 inline tool；只有在任务真正独立且并发有收益时才 fan-out；agent pool 和 team 模式需要项目级验证、清理机制和可观测性后再考虑。

## Retrieval and history budget

基于 [machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/machinelearningmastery-ai-agent-memory-strategy-decision-tree-2026-07-11.md) 的装配约束（长期归属见 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)）：session 是即时工作内存而非档案；历史事件仅在当前步骤相关时按预算检索入窗；稳定事实只暴露当前有效版本（除非显式查询演进史）；程序性资产仅在任务匹配时按需挂载。

## One-screen assembly checklist

1. 固定当前目标、不可变约束和验收标准。
2. 长任务先读取并校验 project state；短任务只保留必要 session 工作集。
3. 注入与任务相关的短小 memory 约束，不加载无关历史。
4. 检索少量相关 Wiki 段落并执行 Freshness Gate；只在需要时补 raw 或实时证据。
5. 操作任务按需加载匹配的 skill；复杂独立子任务隔离给 subagent。
6. 加入最新工具观察，驱逐同键旧状态、过期工具输出与已解决分支。
7. 用探针检查目标、硬约束、工具/格式配置、已处理对象和下一步是否完整。

**[推论] 五项反熵运行时门禁速查**：执行上述 7 步装配时，联合对照 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities) 的 `B_ctx / U_blk / C_total / R_probe` 主模型与动静态子页的一手边界：
- **竞争折算有效窗口（`W_eff`）**：按非字面推理与同键冲突折算后的 $W_{\text{eff}}$ 划拨 `B_ctx`，同键旧状态更新后立即移出窗口（见 [agent-context-engineering](/concepts/agent-context-engineering)）。
- **静态规则遵从（`C_static`）**：在目标任务上检查关键规则能否同时满足；若频繁漏项，将可确定判定的不变量下沉至 Schema 或 Hook，将仅特定任务需要的说明移入按需 Skill（见 [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples)）。
- **追加优先与观察掩码（`M_mask`）**：工具观察占比高的循环优先做入窗前裁剪与批量观察掩码（[The Complexity Trap, arXiv:2508.21433v3](https://arxiv.org/html/2508.21433v3)），避免逐轮改写击穿前缀缓存或高频摘要拉长轨迹（见 [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing)）。
- **高水位压缩与配置重挂载（`H_compact`）**：自主折叠如出现早压，按目标模型标定提示水位（[NOOA](https://arxiv.org/html/2611.34147v1)）；服务端压缩遵循所用端点契约。续接前检查硬约束、输出格式与所需工具，只恢复未结转的配置。
- **规格收敛重开（`R_reset`）**：多轮非可分解任务遭遇需求摇摆与早期错误锚定时（[Lost in Conversation, arXiv:2505.06120v1](https://arxiv.org/html/2505.06120v1)），提炼已确认规格与已验证事实投入干净新会话，不用外部记忆修补污染轨迹。

## Promotion is separate from assembly

内容被加载、压缩或写入 project state，不自动获得进入 memory、skill 或公共 Wiki 的资格；阶段收敛后仅按对应门禁提炼可复用结论。

### Keep the injected layer small

Anthropic 的 [anthropic-components-of-agent-memory-2026-11-07](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/anthropic-components-of-agent-memory-2026-11-07.md) 补强了注入预算原则：持久保存不等于每轮默认加载，错误笔记一旦默认常驻将污染后续所有会话。`[推论]` 顶层应保持小型索引并将细节下沉至按需检索链接（文中产品截断额度仅作实例，离线巩固闭环见 [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops)）。

## Drift signals
出现这些信号时，说明上下文治理需要介入：
- 重复询问已稳定偏好，或重复读取已处理文件、重述旧决策
- memory 混入任务进度、skill 变成长篇概念说明、公共 Wiki 混入私有会话台账
- 长任务靠翻聊天历史才能继续，或多轮纠偏后回复越来越长却反复回到早期错误假设
- subagent 返回冗长过程而非结论与证据指针，或 cron 任务依赖当前会话上下文

## Repair actions
- 过期工具输出或同键旧值 → 入窗前瘦身、观察掩码或移出当前窗口
- 检索切片过多 → 按 `U_blk` 边际价值密度与预算配额去重裁剪
- 长任务依赖聊天回放 → 重建并校验外部 project state
- 多轮需求变更引发早期错误自我锚定 → 合并已确认规格后重开干净会话（`R_reset`）
- 常驻提示词突破约 40 条规则且频繁漏守约束 → 下沉至 Schema/Hook 并拆分按需 skill（`C_static`）
- 独立复杂子任务串味 → 用有界 handoff 隔离 subagent

## Reference deployment policy

profile、gateway、cron、memory 和 subagent 均为可选能力类别；不存在时跳过，具体名称和隔离语义以宿主为准：无明确隔离收益不增设 profile；接入通道不作知识正确性前提；新工作流先经公开或合成 fixture 验证再考虑 skill 化或调度；这些是通用参考规则，不代表任何组件已部署或获得执行授权。

## Relations

- depends_on: [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)
- related: [agent-context-engineering](/concepts/agent-context-engineering), [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops)

