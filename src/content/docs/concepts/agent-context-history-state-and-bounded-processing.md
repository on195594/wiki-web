---
title: Agent Context — History, State and Bounded Processing
created: 2026-10-17
updated: 2026-12-26
type: concept
tags:
  - agent
  - llm
  - context-engineering
  - workflow
sources:
  - raw/articles/langchain-context-engineering-deep-agents-remember.md
  - raw/papers/arxiv-2608-26263-skill-state.md
  - raw/articles/langchain-organizing-context-multi-agent-harness-2026-09-08.md
  - raw/articles/langchain-scaledown-deep-agents-2026-10-13.md
  - concepts/hermes-context-engineering-design-priorities.md
  - concepts/hermes-memory-skills-wiki-boundaries.md
  - https://arxiv.org/pdf/2310.08560
  - https://arxiv.org/html/2608.26263v2
  - https://arxiv.org/html/2508.21433v3
  - https://arxiv.org/html/2604.19572v3
  - https://arxiv.org/html/2510.00615v3
  - https://arxiv.org/html/2509.13313v3
  - https://arxiv.org/html/2510.24699v1
  - https://aclanthology.org/2026.findings-emnlp.1331.pdf
  - https://arxiv.org/html/2611.34147v1
  - https://aclanthology.org/2026.emnlp-main.2396.pdf
  - https://platform.claude.com/docs/en/build-with-claude/context-editing
  - https://platform.claude.com/docs/en/build-with-claude/compaction-threshold
  - https://developers.openai.com/api/docs/guides/compaction
status: stable
description: 说明 Agent 消息历史与运行状态如何裁剪：结合 MemGPT 虚拟分页、入窗前压缩与观察掩码、多尺度轨迹折叠与
  SKILL.state 状态补丁契约、服务端压缩缓存与重挂载边界及子代理有界交接。
volatility: medium
review_by: 2027-02-07
verified_at: 2026-11-02
aliases:
  - agent-context-history-state
  - bounded-context-processing
  - 上下文历史与状态裁剪
  - 有界上下文加工
---

# Agent Context — History, State and Bounded Processing

## Summary

先区分单次输入过大和多轮历史累积。前者可先转储再按需回读，后者可隐藏旧观察、提炼摘要，或在状态字段明确时用经校验的补丁维护进度。比较方案时，同时看任务结果、证据能否恢复和总成本。装配总原则见 [agent-context-engineering](/concepts/agent-context-engineering)，系统提示词、工具与示例见 [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples)。

章节路由：`Message history and state: dynamic, lossy, and task-scoped` · `子代理交接：因果延续与独立判断（Subagent Handoff）` · `专用模型承担有界上下文加工` · `Relations`

## Message history and state: dynamic, lossy, and task-scoped

长历史会同时引入过期目标、已证伪推理、重复工具输出与同键旧状态，稀释模型对当前约束的注意力。Agent 运行状态应从“完整聊天记录”收敛为结构化状态：当前目标、已确认决策、已验证事实及证据指针、待办步骤、失败尝试、风险和停止条件；旧过程留在获授权的项目日志或外部证据存储中按需回读，私有执行记录不因压缩上下文而自动获得公共 Wiki 准入。

跨 `memory / skills / wiki / session` 的长期归属与组合路由分别由 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 与 [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist) 主维护，不在本页重复列举。

### 转储控制输入尖峰，摘要控制历史累积

[langchain-context-engineering-deep-agents-remember](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-context-engineering-deep-agents-remember.md)（Jess Weng，2026-10-14 发布，2026-10-16 提取为选择性来源笔记）将两类增长问题分开：**转储（offloading）**在超大工具结果或长输入进入对话前保存原文，只让预览与可寻址指针进入窗口；**摘要（summarization）**在累计上下文逼近预算时压缩旧交互并保留近期原文。前者挡住单步输入尖峰，后者抑制多轮累积，不可互换；可恢复性的前提是原文仍被持久化且允许按指针回读（文中阈值仅作来源实现说明而非通用默认）。

[TACO，§4.4、§4.6、附录 M](https://arxiv.org/html/2604.19572v3) 对进入历史前的终端输出做规则裁剪。研究者从 Qwen3-Coder-480B 的 TerminalBench 2.0 轨迹中随机抽取 200 对压缩前后观察，模型评审判定其中 96% 保留了潜在关键信息。这个比例以观察对为单位，不能当作逐字段召回率或任务成功率。实际使用还应检查报错、路径、数值和可回读性。

### SKILL.state：状态成为执行真相源，而不是历史摘要

[SKILL.state](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/papers/arxiv-2608-26263-skill-state.md) 的[算法 1](https://arxiv.org/html/2608.26263v2) 每步输入固定规程、当前结构化状态和最新观察。模型提出状态补丁和动作，运行时校验补丁、合并状态，再执行动作。通过结构校验的字段仍可能记错，动作是否获准也需单独判断。

[论文 §4.3、表 1、表 5](https://arxiv.org/html/2608.26263v2) 在 Warehouse 的 100 步任务上使用 Gemini-3-Flash。表 1 比较五个随机种子的均值，SKILL.state 的全程总 Token 约为 Stateful 基线的 1/16。表 5 另做近似预算对照，滑动窗口与 SKILL.state 的每次调用平均提示长度分别为 1,800 和 1,905 Token，得分为 0.18 和 0.94。分母是可采取动作的事件数，衡量其中正确完成动作的比例，不能解读成整条任务的通关率。

[结构化策略折叠（SSF），图 5、表 2](https://aclanthology.org/2026.findings-emnlp.1331.pdf) 做的是数学推理实验。图 5 中完整方案与全历史基线的平均准确率相差 11.6 个百分点，这个差值包含压缩的贡献。要比较移除代码的影响，可看表 2 的 Qwen3-32B 在 AIME24 上的消融，完整方案为 84.0%，仅保留摘要为 77.3%。

**适用边界**　[SKILL.state，§5.7、§7](https://arxiv.org/html/2608.26263v2) 的 Gemma-4-31B 失败日志中，过早覆盖或删除状态是最常见的错误。状态结构需边做边发现、早期观察的价值延迟显现、或验收本身需要历史时，应保留可回读的原始证据。该实现以单个 Agent 为主，多写者的合并冲突还需另行处理。

**工程建议**　把固定目标、权限和停止条件与可变进度分开。补丁明确声明哪些字段新增、修改或删除。合并时检查必保事实和业务约束，遇到冲突保留原状态及证据，核实后再继续。

### 虚拟上下文分页、观察掩码与五类动态裁剪算子对照

[MemGPT，§2、图 3](https://arxiv.org/pdf/2310.08560) 区分模型实际读取的主上下文与需显式调入的外部存储。选型时先判断历史中的哪部分仍会改变下一步动作。

- **工具输出密集。** [The Complexity Trap，图 1、附录 D.4](https://arxiv.org/html/2508.21433v3) 中，工具观察约占 SWE-agent 平均每轮 Token 的 84%，来自 SWE-bench Lite-50 预实验。[表 1、表 4](https://arxiv.org/html/2508.21433v3) 则在 SWE-bench Verified 上按模型配对比较 500 个实例。Qwen3-Coder 480B 使用观察掩码后，平均每例成本比原始基线低 52.7%。解决率相差 +1.4 个百分点，95% 配对区间为 −1.6 至 +4.4 个百分点，无法据此确定有提升。Gemini 2.5 Flash（thinking）使用掩码、摘要时，解决率分别比原始基线低 4 和 9 个百分点。
- **线索分散。** [ACON，表 1](https://arxiv.org/html/2510.00615v3) 分别列出任务完成得分、步数与峰值输入量。[ReSum，算法 1](https://arxiv.org/html/2509.13313v3) 用周期性摘要延续搜索。[AgentFold，图 3](https://arxiv.org/html/2510.24699v1) 的 BrowseComp 轨迹样本中，平均上下文从约 3.5K 增至 100 轮时约 7K Token。该图反映增长过程，不能作为固定上限或总成本节省比例。
- **让模型决定何时压缩。** [NOOA，§3–4、图 3–4、图 8](https://arxiv.org/html/2611.34147v1) 在 OfficeQA Pro v2 的 90 道题上比较宿主定时摘要与模型自主折叠。32K 预算下 GPT-6.1 Sol 的得分从 21% 升至 56%，错误运行计入分母。两组还同时改变了可用工具、用量提示和触发方式。收益随模型、预算和基准变化，不能把差值都归因于某个触发阈值。

下表给出工程建议。[压缩失效分类，§5、图 3](https://aclanthology.org/2026.emnlp-main.2396.pdf) 将错误分为压缩前选错时机、对象或粒度，压缩中丢失信息，以及压缩后无法访问。验收时按错误最先出现的阶段排查，缓存与总成本分别见 [agent-resource-optimization](/concepts/agent-resource-optimization) 和 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)。

| 方法 | 适用情况 | 最小检查 |
| --- | --- | --- |
| 入窗前转储或裁剪 | 单次文件、终端输出过大 | 预览保留关键报错，转储的原文能按指针回读。规则裁剪本身不保证可恢复 |
| 观察掩码 | 旧工具输出反复占用窗口 | 保留动作和近期观察，较早的结果换成占位符。复测失败重试所需历史和改写前缀后的缓存成本 |
| 摘要或分段折叠 | 对话或搜索线索跨越多轮 | 抽查早期证据、失败原因和未决问题，记录总步数及额外摘要调用 |
| 状态补丁 | 规程明确，下一步所需字段可列举 | 测试漏字段、错误删除和状态恢复 |
| 模型自主折叠 | 模型可主动归档并回读资料 | 检查首次折叠时机、实际回读和最终答案，按模型与任务调节提示 |

### 托管 API 服务端上下文编辑与压缩契约（Server-Side Compaction）

接入厂商原生服务端清理或 Compaction 接口时，宿主必须显式处理缓存断点、思考块剥离与配置重挂载（`H_compact` 门禁）：

> [!volatile]
> verified_at: 2026-11-30
> review_by: 2027-03-02
> source: https://platform.claude.com/docs/en/build-with-claude/context-editing
>
> **Anthropic Claude 服务端编辑与 Compaction 边界**（同时核对 [Compaction Threshold 文档](https://platform.claude.com/docs/en/build-with-claude/compaction-threshold)，2026-11-30 在线核验）：提供工具结果清理 `clear_tool_uses_20250919`（默认 `100K` 触发留 `3` 次，宜配 `clear_at_least` 批量摊销缓存重建）、思考块清理 `clear_thinking_20251015` 与服务端摘要 `compact_20260112`（最低 `50K`、默认 `150K`；Python SDK 客户端 `compaction_control` 已在 v1.0 移除）。如需独立缓存系统提示，可在其末尾设置 `cache_control` 断点；回插压缩前的消息时，受前缀绑定约束的模型需移除失配的 `thinking` 和 `redacted_thinking` 块，或在支持的模型、思考模式及 beta 配置下使用 `drop_block`；计费须累加 `usage.iterations` 数组。

> [!volatile]
> verified_at: 2026-11-30
> review_by: 2027-03-02
> source: https://developers.openai.com/api/docs/guides/compaction
>
> **OpenAI Responses API 服务端 Compaction 重挂载边界**（2026-11-30 在线核验）：自动模式在 `POST /v1/responses` 的 `context_management` 中设置 `compact_threshold`，可与 `store=false` 配合。独立端点 `POST /v1/responses/compact` 返回**完整的压缩窗口**；下一轮须按原顺序传入全部返回项，不能只取加密的 `compaction` 项。若输入含 `configuration_update`，先分别保存最后显式设置的 `reasoning.effort`、`text.format`，从输入中仅移除更新项；在返回窗口之后、下一条用户消息之前用一条新更新恢复已保存的字段。保留原请求级配置；此前通过 `additional_tools` 声明且下一步仍需使用的工具，要重新提供。

## 子代理交接：因果延续与独立判断（Subagent Handoff）

[langchain-organizing-context-multi-agent-harness-2026-09-08](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-organizing-context-multi-agent-harness-2026-09-08.md) 区分了继承父级历史的派生子代理（forked subagents）与隔离子代理（isolated subagents）。在不假设宿主提供会话 fork 原语时，按角色职责执行有界交接（bounded handoff）：

- **延续已诊断工作的执行者/修复者（Worker / Fixer）**：传递已验证诊断结论、精确文件路径或提交 SHA、已确认决策、失败检查项与预期产物，避免重复探索且不拷入无关对话噪音。
- **独立审查者/验证者（Reviewer / Verifier）**：仅传递冻结待审产物、验收标准与项目规则，显式省略父代理诊断假设与期望结论，防锚定偏差削弱审查独立性（见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）。
- **平行研究者（Researcher）与记忆提炼者（Memory Extraction）**：平行研究者仅接收自包含问题、来源要求与输出契约；记忆提炼仍受存储边界与显式写入授权约束。在缺乏实测缓存命中率与有效质量对比前，优先采用显式有界证据包交接而非全量历史 fork。

## 专用模型承担有界上下文加工

[langchain-scaledown-deep-agents-2026-10-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-scaledown-deep-agents-2026-10-13.md)（2026-10-13 厂商集成说明，2026-10-14 编译为选择性来源笔记）提供了主模型与轻量专用模型的分工实例：主模型负责规划、编码与开放式生成，专用模型按需承担有界加工（不指定产品依赖，也不要求每轮额外调用）：

- **历史总结**：按窗口预算触发，保留近期消息，将旧历史整理为意图、摘要、产出物和下一步；总结失败回退原历史不保证后续不超窗，也不替代经校验状态与外部轨迹。
- **定向工具输出压缩**：主模型用 `compression_query` 指定关注点，中间件执行前剥离该参数并压缩返回结果，同时标明压缩意图、前后长度与无参回读全文的方法，防止局部摘录冒充完整观察。
- **有来源边界的字段抽取**：只读用户消息、不读助手回复，未出现字段留空；结构合法或出自用户均不等同于业务真实性与高风险动作执行授权。
- **辅助漂移检测**：以 `progressing / looping / drifting` 辅助识别轨迹退化；分类得分不等于已校准概率，硬停止边界仍归 [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering)。

选择顺序与总成本验收沿用 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)，概率模型与确定性规则边界沿用 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary)。`[推论]` 可恢复压缩必须保留可访问原始结果或稳定指针（动态网页或有副作用工具不可靠重跑恢复）；文中性能倍数与 `80%` 触发、`0.8` 熔断值仅作来源记录，不构成生产默认配置或运行时变更授权。

## Relations
- refines: [agent-context-engineering](/concepts/agent-context-engineering)
- depends_on: [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)
- related: [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [agent-resource-optimization](/concepts/agent-resource-optimization)

