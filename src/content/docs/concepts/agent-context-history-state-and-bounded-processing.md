---
title: Agent Context — History, State and Bounded Processing
created: 2026-10-17
updated: 2026-12-02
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
  - https://arxiv.org/abs/2310.08560
  - https://arxiv.org/html/2608.26263v2
  - https://arxiv.org/html/2508.21433v3
  - https://arxiv.org/html/2604.19572v3
  - https://arxiv.org/html/2510.00615v3
  - https://arxiv.org/html/2509.13313v3
  - https://arxiv.org/html/2510.24699v1
  - https://aclanthology.org/2026.findings-emnlp.1331.pdf
  - https://arxiv.org/abs/2610.28577
  - https://arxiv.org/html/2611.34147v1
  - https://aclanthology.org/2026.emnlp-main.2396/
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

本页是 [agent-context-engineering](/concepts/agent-context-engineering) 的子主题，处理“随执行推进而增长的上下文”：消息历史、运行状态、轨迹压缩原语、子代理交接和专用模型的有界加工。核心结论是：历史是有损且随任务变化的动态面，应按任务主导负载（工具观察密集 vs. 稀疏多跳线索 vs. 闭合程序态）选择入窗前裁剪、观察掩码、轨迹折叠或经校验的状态补丁，完整轨迹留在外部证据层可寻址回读。静态上下文面（system prompt、tools、examples）见 [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples)。

章节路由：`Message history and state: dynamic, lossy, and task-scoped` · `子代理交接：因果延续与独立判断（Subagent Handoff）` · `专用模型承担有界上下文加工` · `Relations`

## Message history and state: dynamic, lossy, and task-scoped

长历史会同时引入过期目标、已证伪推理、重复工具输出与同键旧状态，稀释模型对当前约束的注意力。Agent 运行状态应从“完整聊天记录”收敛为结构化状态：当前目标、已确认决策、已验证事实及证据指针、待办步骤、失败尝试、风险和停止条件；旧过程留在获授权的项目日志或外部证据存储中按需回读，私有执行记录不因压缩上下文而自动获得公共 Wiki 准入。

跨 `memory / skills / wiki / session` 的长期归属与组合路由分别由 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 与 [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist) 主维护，不在本页重复列举。

### 转储控制输入尖峰，摘要控制历史累积

[langchain-context-engineering-deep-agents-remember](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/langchain-context-engineering-deep-agents-remember.md)（Jess Weng，2026-10-14 发布，2026-10-16 提取为选择性来源笔记）将两类增长问题分开：**转储（offloading）**在超大工具结果或长输入进入对话前保存原文，只让预览与可寻址指针进入窗口；**摘要（summarization）**在累计上下文逼近预算时压缩旧交互并保留近期原文。前者挡住单步输入尖峰，后者抑制多轮累积，不可互换；可恢复性的前提是原文仍被持久化且允许按指针回读（文中阈值仅作来源实现说明而非通用默认）。

在终端与命令行场景中，[TACO（2026-05, arXiv:2604.19572v3）](https://arxiv.org/html/2604.19572v3) 在原始终端输出进入历史前执行规则裁剪。压缩质量抽评中，`96.0%` 的样本被判定保留了潜在关键信息；这不是逐字符串召回率。TerminalBench 准确率提高 1–4 个百分点，其他下游基准总 Token 减少 `12%–27%`。裁剪不改写已有前缀，但不保证服务端缓存命中。

### SKILL.state：状态成为执行真相源，而不是历史摘要

[arxiv-2608-26263-skill-state](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/papers/arxiv-2608-26263-skill-state.md)（Badhe, Tiwari & Chung，EMNLP 2026，[arXiv:2608.26263v2](https://arxiv.org/html/2608.26263v2)）把“状态卡优于 transcript”推进成了明确的运行时契约：每一步只向模型提供不可变 Skill 规范 `P`、当前结构化状态 `Σ_t` 和最新观察 `O_t`；模型提出状态补丁与动作，确定性运行时负责校验、合并和执行，旧推理与旧观察留存外部 append-only 日志供审计与恢复。

论文的核心增量是把未来决策依赖从自然语言历史迁移为经校验的当前状态：Warehouse 100 步实验中 Stateful 基线消耗 `1,062,387` Token，而 `SKILL.state` 仅用 `65,408` Token（降幅 `16.2×`）；约 `1,800` Token 等预算对照中，滑动窗口、LLMLingua 与 `SKILL.state` 得分分别为 `0.18`、`0.22` 和 `0.94`，并在 InterCode CTF（`54.2%`，`+7.8` pp）与 τ-Bench 验证了跨任务有效性；结构化策略折叠（[SSF, EMNLP 2026 Findings](https://aclanthology.org/2026.findings-emnlp.1331.pdf)）亦证明可执行符号状态贡献了 `+11.6%` 的长程推理增益（具体数值受各自 Schema、模型与评测环境约束）。

对 AI Agent，长程状态至少拆分为：**不可变契约**（目标、Skill/Spec、权限与停止条件）、**可变执行状态**（阶段、已验证事实、决策、待办、失败记录与下一动作）、**增量状态补丁**（仅声明新增/修改/显式空值删除，禁止隐式整包覆写）、**证据指针**与**外部审计轨迹**。

`[推论]` 状态合并必须附带版本号、Schema 校验、失败回滚与 `R_probe` 必保事实探针：当 Schema 需动态探索、早期观察延迟显现价值、多写者并发或模型结构化更新不可靠时（如论文中 `Gemma-4-31B-it` 在 100 步得分跌至 `0.42`，其中 `68%` 失败源于过早覆写或误删字段），应保留外部历史检索或采用混合模式。

### 虚拟上下文分页、观察掩码与五类动态裁剪算子对照

Charles Packer 等（UC Berkeley，[MemGPT, arXiv:2310.08560](https://arxiv.org/abs/2310.08560)）提出将受限窗口视为高速主存（`Main Context`）、将历史队列与知识库视为外存，通过水位中断显式换入/换出。2025–2026 年生产级基准进一步揭示了按任务主导负载选型的三条实证规律：

1. **编码轨迹的“复杂度陷阱”（Observation Masking vs. LLM Summary）**：Lindenbauer 等（JetBrains Research，*The Complexity Trap*，[arXiv:2508.21433v3](https://arxiv.org/html/2508.21433v3)）在 SWE-bench Verified（$n=500$）上实测指出，编码 Agent 单轮上下文约 **`84%` 为工具观察**；仅保留完整动作/推理链并将 $M=10$ 步前旧观察替换为占位符的**确定性观察掩码**即可降本 **`50.9%–56.1%`**，解决率持平或优于 LLM 摘要（`Qwen3-Coder 480B` 掩码 `54.8%` vs. 摘要 `53.8%` vs. 原生 `53.4%`），且避免 LLM 摘要抚平失败信号诱发的 **`+13%–15%` 轨迹拉长**（$W=10$ 掩码配 `~30K` 延迟摘要可再省 `7%–11%` 并提分 `+2.6` pp）。**反例边界**：在 `Gemini 2.5 Flash (thinking)` 上掩码（`-9.9%`）与摘要（`-22.3%`）均低于原生（`40.4%`），且重试密集型 OpenHands 需放宽至 $M=58$。
2. **多跳搜索与应用编排的主动折叠**：当关键线索稀疏散布于数十步交互中时，[ACON（arXiv:2510.00615v3）](https://arxiv.org/html/2510.00615v3)（降峰值 Token `26%–54%`；AppWorld 上 Qwen3-14B 从 `25.6%` 提至 `33.9%`，相对提升 `32.4%`；框架支持历史和观察压缩）、[ReSum（arXiv:2509.13313v3）](https://arxiv.org/html/2509.13313v3) 与 [AgentFold（arXiv:2510.24699v1）](https://arxiv.org/html/2510.24699v1)（100 轮稳态约 `7K` Token，较 ReAct 缩减 `92%`）优于简单截断。
3. **模型自主折叠与“上下文焦虑”水位锚定**：[NOOA（Devoto et al., 2026-11, arXiv:2611.34147v1）](https://arxiv.org/html/2611.34147v1) 暴露可逆折叠 `events.collapse` 与实时水位，在 OfficeQA Pro v2 的 32K 预算下，GPT 6.1 的得分从宿主定时压缩的 `21%` 升至模型自主折叠的 `56%`。实验分别采用宿主 `80%` 触发和提示模型到 `85%` 再考虑折叠；移除提示后，Kimi（128K）与 DeepSeek（256K）的首次折叠水位中位数分别降至 `29%`、`40%`。两者在大预算下的得分比宿主基线低约 8 个百分点；GPT 和 Opus 未见同等降幅。

`[推论]` 对齐 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities) 与 [EMNLP 2026 三阶段失效分类](https://aclanthology.org/2026.emnlp-main.2396/)（`F1` 早压/误删、`F2` 压缩失真、`F3` 存而不读），五类动态算子分工如下：

| 裁剪算子 | 转换形式与最优负载 | 缓存特性（[agent-resource-optimization](/concepts/agent-resource-optimization)）与门禁保护 |
| :--- | :--- | :--- |
| **入窗前转储/瘦身（Offloading / TACO）** | $O_t \mapsto (\text{Prune}(O_t), \text{URI}_t)$；大文件与终端日志 | 不回改旧消息，已有前缀仍可复用；保留尾部报错与分页回读句柄防 `F2` |
| **观察掩码（Observation Masking）** | 旧观察 $o_{t-M}$ 换占位符，留完整动作/推理链；编码循环 | 逐轮改写破缓存，宜批量清理（或自托管 [AKV](https://arxiv.org/abs/2610.28577)）；按重试步长与 thinking 敏感度标定 $M$ |
| **多尺度折叠（Summarization / AgentFold）** | $H_{1:t-k} \mapsto S_{\text{fold}}$；开放对话与多跳网页搜索 | 防抚平报错拉长轨迹 `+13%–15%`；若同时压缩历史与当前观察，分别检查必保事实与当前决策所需证据 |
| **状态补丁投影（`SKILL.state`）** | $\Sigma_{t+1} = \text{Merge}(\Sigma_t, \Delta_t)$；闭合 Schema 程序态 | 防模型过早覆写/误删（`68%` 失败源）；宿主 Schema + 非空不变量校验与回滚 |
| **模型自主折叠（NOOA）** | 模型按水位折叠并按标签回读原文；多表长文档对账 | 若观测到过早折叠，按模型与任务标定提示水位；验证原文可按标签回读 |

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

[langchain-organizing-context-multi-agent-harness-2026-09-08](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/langchain-organizing-context-multi-agent-harness-2026-09-08.md) 区分了继承父级历史的派生子代理（forked subagents）与隔离子代理（isolated subagents）。在不假设宿主提供会话 fork 原语时，按角色职责执行有界交接（bounded handoff）：

- **延续已诊断工作的执行者/修复者（Worker / Fixer）**：传递已验证诊断结论、精确文件路径或提交 SHA、已确认决策、失败检查项与预期产物，避免重复探索且不拷入无关对话噪音。
- **独立审查者/验证者（Reviewer / Verifier）**：仅传递冻结待审产物、验收标准与项目规则，显式省略父代理诊断假设与期望结论，防锚定偏差削弱审查独立性（见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）。
- **平行研究者（Researcher）与记忆提炼者（Memory Extraction）**：平行研究者仅接收自包含问题、来源要求与输出契约；记忆提炼仍受存储边界与显式写入授权约束。在缺乏实测缓存命中率与有效质量对比前，优先采用显式有界证据包交接而非全量历史 fork。

## 专用模型承担有界上下文加工

[langchain-scaledown-deep-agents-2026-10-13](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/langchain-scaledown-deep-agents-2026-10-13.md)（2026-10-13 厂商集成说明，2026-10-14 编译为选择性来源笔记）提供了主模型与轻量专用模型的分工实例：主模型负责规划、编码与开放式生成，专用模型按需承担有界加工（不指定产品依赖，也不要求每轮额外调用）：

- **历史总结**：按窗口预算触发，保留近期消息，将旧历史整理为意图、摘要、产出物和下一步；总结失败回退原历史不保证后续不超窗，也不替代经校验状态与外部轨迹。
- **定向工具输出压缩**：主模型用 `compression_query` 指定关注点，中间件执行前剥离该参数并压缩返回结果，同时标明压缩意图、前后长度与无参回读全文的方法，防止局部摘录冒充完整观察。
- **有来源边界的字段抽取**：只读用户消息、不读助手回复，未出现字段留空；结构合法或出自用户均不等同于业务真实性与高风险动作执行授权。
- **辅助漂移检测**：以 `progressing / looping / drifting` 辅助识别轨迹退化；分类得分不等于已校准概率，硬停止边界仍归 [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering)。

选择顺序与总成本验收沿用 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)，概率模型与确定性规则边界沿用 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary)。`[推论]` 可恢复压缩必须保留可访问原始结果或稳定指针（动态网页或有副作用工具不可靠重跑恢复）；文中性能倍数与 `80%` 触发、`0.8` 熔断值仅作来源记录，不构成生产默认配置或运行时变更授权。

## Relations
- refines: [agent-context-engineering](/concepts/agent-context-engineering)
- depends_on: [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)
- related: [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [agent-resource-optimization](/concepts/agent-resource-optimization)

