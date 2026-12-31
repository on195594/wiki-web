---
title: Subagent Orchestration Patterns
created: 2026-05-07
updated: 2026-12-26
type: concept
tags:
  - agent
  - subagent
  - multi-agent
  - orchestration
  - workflow
  - governance
sources:
  - raw/articles/minimax-bunny-attention-efficiency-2026-12-26.md
  - https://x.com/Shijie_MiniMax/status/2135958034560291222
  - https://arxiv.org/abs/2612.13801
  - raw/articles/philschmid-subagent-patterns-2026-05-05.md
  - raw/articles/alphasignal-agent-orchestration-patterns-2026-05-05.md
  - raw/articles/gptcentral-ultimate-guide-building-ai-agents-2026-06-05.md
  - raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md
  - raw/articles/langchain-paid-media-agent-2026-09-13.md
  - raw/articles/langchain-organizing-context-multi-agent-harness-2026-09-08.md
  - https://www.nature.com/articles/s42256-026-01268-y
  - https://arxiv.org/abs/2512.08296
  - https://www.semanticscholar.org/paper/Analysis-of-Programs-for-Parallel-Processing-Bernstein/f262d0aee47c1f9a047750957c25d4ffb9579b21
  - docs:https://a2a-protocol.org/latest/specification/
  - https://www.linuxfoundation.org/press/a2a-protocol-surpasses-150-organizations-lands-in-major-cloud-platforms-and-sees-enterprise-production-use-in-first-year
  - https://a2a-protocol.org/latest/whats-new-v1/
  - https://a2a-protocol.org/latest/blog/2026/08/27/a-new-chapter-for-a2a-joining-the-agentic-ai-foundation/
  - https://github.com/a2aproject/A2A/releases
  - https://agent2agent.info/docs/reference/interoperability/
  - https://arxiv.org/html/2609.10871v3
  - https://arxiv.org/html/2605.05440v1
  - https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-agent-confused-deputy-prompt-injection/
  - https://openai.github.io/openai-agents-python/handoffs/
  - https://adk.dev/2.0/
  - https://www.anthropic.com/research/multi-agent-research-system
  - concepts/agent-orchestration-production-tradeoffs.md
  - concepts/mcp-stateless-architecture-and-authorization-boundaries.md
  - comparisons/agent-tool-and-interoperability-paradigms.md
  - https://x.com/0xWhitemon/status/2119430401701621865
status: stable
volatility: medium
review_by: 2027-01-24
description: 分类 inline、fan-out、pool、team 与跨边界 A2A v1.0.1 协作模式，用提前启动测试识别并行候选，再检查
  Bernstein 读写不交条件、协调成本与 A2ABreak 委托隔离。
aliases:
  - subagent-patterns
  - 子代理编排模式
  - 并发分片与跨边界委托模式
  - 提前启动测试
  - early-start-test
verified_at: 2026-11-02
---

# Subagent Orchestration Patterns

## Summary

Subagent orchestration should be chosen by lifecycle complexity, not by how impressive the architecture sounds. The useful ladder is: one-shot subagent calls, parallel fan-out, persistent agent pools, and direct agent teams. AI Agent should default to the simplest mode that gives isolation and verifiable output, then only move up the ladder when the task has real concurrency or stateful-collaboration needs.

This page synthesizes Phil Schmid's 2026 article [philschmid-subagent-patterns-2026-05-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/philschmid-subagent-patterns-2026-05-05.md) into AI Agent operating knowledge, and is complemented by AlphaSignal's benchmark-oriented trade-off analysis ([alphasignal-agent-orchestration-patterns-2026-05-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/alphasignal-agent-orchestration-patterns-2026-05-05.md), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs)). It complements [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), which says when to use subagents, and [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types), which classifies external coding-agent interaction modes.

章节路由：`Core pattern` · `Single-agent first escalation rule` · `Four orchestration modes` · `提前启动测试` · `Production trade-off layer` · `AI Agent adoption order` · `Operating rules` · `What uncertainty this solves` · `What this adds to the existing wiki` · `Evidence boundary for adoption` · `Relations`

## Core pattern

The core question is: **how much lifecycle control does the main agent need over its subagents?**

- If the subtask is independent and returns one result, use an inline subagent call.
- If several independent subtasks can run at once, use fan-out and gather results.
- If a specialist needs memory across multiple exchanges, use a persistent agent pool.
- If coordination itself exceeds what the main agent can manage, only then consider an agent team with direct inter-agent messaging.

Each step increases infrastructure burden, context risk, observability difficulty, and required model capability.

## Single-agent first escalation rule

GPT Central's 2026 guide [gptcentral-ultimate-guide-building-ai-agents-2026-06-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/gptcentral-ultimate-guide-building-ai-agents-2026-06-05.md) adds a useful pre-orchestration rule: before adding subagents, first decide whether the task needs an agent at all, then maximize the simplest single-agent design.

AI Agent interpretation:

```text
rules/script/workflow automation
→ single agent with clear model, tools, instructions, stop conditions
→ inline or fan-out subagents
→ persistent pools or teams only after project-local validation
```

Use deterministic automation when fixed rules, SQL, scripts, or API workflows can cover the task. Use an agent when the task requires ambiguity handling, context-sensitive judgment, multi-step decisions, or dynamic tool use. Escalate from one agent to subagents only when the single agent shows real instruction overload, unstable tool choice, domain-role conflict, or measurable need for independent parallel work.

This rule complements [agent-context-engineering](/concepts/agent-context-engineering) on tool/instruction/context boundaries and [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) on evidence-backed rule escalation: do not upgrade a useful rule of thumb into default behavior without local validation.

This source is a general tutorial rather than production evidence, so it strengthens the page's conservative adoption rule but does not by itself justify new active skills, runtime config, cron jobs, MCP tools, or default multi-agent behavior.

### Single-agent baseline before multi-agent escalation

[nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md)（Yubin Kim 等，2026，[*Nature Machine Intelligence*](https://www.nature.com/articles/s42256-026-01268-y)，预印本 [arXiv:2512.08296](https://arxiv.org/abs/2512.08296)）证实多智能体协作并不天然优于单 Agent：收益取决于**任务可分解性**与**协调损耗边界**，而非名义任务难度或代理人数；弱耦合、可独立核验的子任务才适合 fan-out，强顺序依赖或共享可变状态的任务拆分为多代理反而容易因协调开销与共模误差导致净收益转负（260 种配置基准对比、错误放大倍数、净效用账本 $\Delta U_{\text{multi}}(k)$ 及 `pass^k / c_err / T_pivot / C_coord` 四维裁决矩阵统一由 [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) 主维护；失效模式分类见 [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes)）。

[推论] AI Agent rule: establish the single-agent baseline, identify a real bottleneck, confirm genuine parallelism, define merge and verification criteria, then run a small comparison. Agreement among similar agents is not independent evidence; parent-level evidence review remains mandatory. Do not create a multi-agent workflow, pool, team, or router without local evidence that the gain exceeds communication, context, latency, and error-propagation costs.

### 单任务长跑与多任务统筹

[推论] 一件事跨日执行，先问中断后能否从检查点恢复并验证结果；多件事独立推进，才问是否值得由一个协调者维护各自的约束、汇总阻塞并核验产物。统一汇报入口不要求把执行上下文合并。若下一步必须等上一步的结果，优先保留单会话，避免反复交接。

[MiniMax Bunny 案例](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/minimax-bunny-attention-efficiency-2026-12-26.md) 中，团队对并行三件或五件任务做了模拟比较。阅读与切换开销的折算结果支持试验集中协调，但不是并发门槛。可先比较独立窗口与统一汇报下的重读时间、遗漏约束和返工，见 [ai-agent-human-outcome-design-principle](/concepts/ai-agent-human-outcome-design-principle)。

## Four orchestration modes

### 1. Inline tool: subagent as one function call

The main agent calls a subagent the same way it calls a normal tool. The subagent receives a bounded task, runs in its own context, and returns one result.

Use for:
- code review
- source extraction
- file analysis
- focused research
- test generation
- independent verification

AI Agent mapping:
- A host-supported one-shot delegation call belongs here; the tool name and lifecycle depend on the host.
- The parent agent keeps the goal, constraints, decision authority, and verification responsibility.
- The subagent should return conclusions, evidence, paths/URLs/commands, and risks — not a full transcript.

Failure mode:
- No mid-task correction. If the subagent misunderstands, the parent only learns when the result returns.

### Context handoff by role (`Isolated` vs. `Fork` cost–bias trade-off)

The lifecycle mode and the context-handoff mode are separate decisions. [langchain-organizing-context-multi-agent-harness-2026-09-08](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-organizing-context-multi-agent-harness-2026-09-08.md) proposes full-context forks (`mode: "fork"`) for workers that continue a supervisor's diagnosis and isolated contexts (`mode: "isolated"`) for reviewers and self-contained researchers. `[推论]` Treat this as a role-first decision, not a measured optimum: independent reviewers and self-contained researchers receive isolated task context without the parent's expected conclusion. For continuation workers, compare evidence rediscovery cost, anchoring risk and duplicated history, then prefer a bounded evidence packet; a full fork is optional only when the history itself is necessary evidence and sharing it is authorized. If roles overlap, preserve the independent-review boundary or split the roles rather than silently selecting a mode.
Without assuming that AI Agent exposes a literal fork mode, preserve the useful distinction with the smallest existing mechanism:

- **Continuation worker / fixer**: include a bounded evidence packet containing the verified diagnosis, exact paths or SHAs, prior decisions, failing check, constraints and expected artifact. Do not make it rediscover facts the parent has already verified.
- **Independent reviewer / verifier**: provide the frozen diff or artifact, acceptance criteria and necessary project rules, but omit the parent's reasoning and expected conclusion to reduce anchoring; shared models, training or evidence can still correlate errors ([ai-assumption-challenger-before-execution](/concepts/ai-assumption-challenger-before-execution)).
- **Self-contained researcher**: provide the question, source standard and output contract only; this keeps parallel fan-out from duplicating irrelevant history.
- **Memory-oriented child**: use only when the conversation itself is necessary evidence, and retain AI Agent's existing privacy, layer-routing and explicit write-authorization boundaries.

Prompt-cache savings are a possible property of LangChain's full fork, not an AI Agent default. Add a fork-like runtime only after a real workload shows repeated rediscovery that bounded evidence packets cannot solve and a comparison measures quality, latency and token cost. 2026 主流框架进一步把交接边界原语化：[OpenAI Agents SDK Handoffs](https://openai.github.io/openai-agents-python/handoffs/) 提供 `input_filter` 过滤下一代理收到的输入，`RunConfig.nest_handoff_history`（可由单个 `handoff()` 覆盖）为默认关闭的 opt-in beta；`is_enabled` 在 SDK 准备可用 handoff、模型返回参数之前求值，不能据参数授权，依赖解析后字段的授权应在 `on_handoff` 开头、任何副作用之前检查，失败时抛出异常；[Google ADK 2.0](https://adk.dev/2.0/) 的 TypeScript / Go Event 结构提供 `isolationScope` 字段，限制哪些代理上下文能在 LLM 提示历史中看到该事件（Python 2.0 未列出该字段）；[Anthropic Multi-Agent Research System](https://www.anthropic.com/research/multi-agent-research-system) 则让子代理把产物存入外部系统、只向协调者回传轻量引用，以减少“传话游戏”式的信息失真。

### 2. Fan-out: spawn independent agents and wait for results

The main agent separates dispatch from collection. It spawns multiple independent workers, continues other work if useful, then gathers results.

Use for:
- parallel source collection
- independent code review angles
- comparing alternatives
- sharded audits
- multi-file or multi-module inspections with low coupling

AI Agent mapping:
- Batch delegation is an option only when the host supports bounded parallel tasks.
- The parent must synthesize and verify results instead of forwarding subagent self-reports as facts.
- This is useful only when tasks are genuinely independent enough to justify coordination overhead.

Failure mode:
- Premature fan-out creates duplicate work and inconsistent assumptions. The parent must pass enough shared context to each worker.

#### 提前启动测试

对每条 `A → B`，用 [Whitemon（2026-11-08）的 Early-Start Test](https://x.com/0xWhitemon/status/2119430401701621865) 追问一句，**如果 B 在 A 完成前就开始，具体会破坏什么？** 如果 B 必须等待某项产物、状态变更或审批，就保留这项依赖。如果唯一理由是“一直按这个顺序做”，可将 B 列为并行候选。

例如，修复登录跳转时，可以在同一份只读基线上排查计费模块是否调用了相关函数；要验证计费模块在**修复后**的行为，就必须等补丁可用。拆开“查调用点”和“验证修复”，比让整项排查等待更准确。

**[推论] 启动前还要检查共享状态。** 按下节核对共享文件、数据库记录和完成标记的读写冲突。依赖尚未查清或冲突无法解决时，保留串行。即使并发安全，也要比较能省下的等待时间和分发、合并、复核成本。没有净收益时沿用单一流程。

#### Context isolation is not execution isolation (Bernstein's disjoint state conditions)

[langchain-paid-media-agent-2026-09-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-paid-media-agent-2026-09-13.md) reports two concrete parent-worker failures. Two platform workers had separate context windows but wrote to the same report path and shared one `done` flag; the first completion could make the second stop without an artifact. Another worker could not determine whether PDF rendering had succeeded, repeatedly inspected files and eventually tried to rebuild the PDF. (The same report also notes that moving deterministic data aggregation from in-context LLM reasoning—`3.9M` input tokens, `1,112s`, `>$3`—to Python execution cut runtime to `85s` and cost by `~40x`, while progressive 3-step tool discovery reduced first-turn tool context from `~38,000` to `~12,000` tokens across 60 runs.)

From concurrent programming theory (A. J. Bernstein, 1966, [*Analysis of Programs for Parallel Processing*](https://www.semanticscholar.org/paper/Analysis-of-Programs-for-Parallel-Processing-Bernstein/f262d0aee47c1f9a047750957c25d4ffb9579b21), *IEEE Transactions on Electronic Computers*, EC-15(5), 757–763, DOI: `10.1109/PGEC.1966.264565`), disjoint LLM context windows ($\text{Ctx}_i \cap \text{Ctx}_j = \emptyset$) do not guarantee order-independent parallel execution unless external read sets $\mathcal{R}_i$ and writable state/artifact sets $\mathcal{W}_i$ (output paths, database rows, lifecycle flags) also satisfy pairwise non-interference for all concurrent workers $i \neq j$:
$$\mathcal{W}_i \cap \mathcal{W}_j = \emptyset \;\land\; \mathcal{R}_i \cap \mathcal{W}_j = \emptyset \;\land\; \mathcal{W}_i \cap \mathcal{R}_j = \emptyset$$

The narrow fix was per-worker output paths and completion state ($\mathcal{W}_i \cap \mathcal{W}_j = \emptyset$), a three-tool child surface（read context、compute、render）, and one mechanical stop condition: successful render means done ($\Phi_{\text{done}}(w_i) = 1$). The reusable rule is broader than context separation: each child needs isolated writable state, a bounded tool set, an exact return artifact, explicit failure semantics and a completion condition the parent can verify. Shared paths or lifecycle flags turn nominally parallel work into hidden coupling.

### 3. Agent pool: persistent workers with messages

The main agent keeps long-lived specialist agents and sends multiple messages over time. Workers retain conversation state and can be asked to revise, fact-check, or continue from prior context.

Use only when:
- the specialist's accumulated context materially improves the result
- the task spans multiple rounds
- restarting a fresh subagent would repeatedly lose important state

AI Agent mapping:
- Treat this as an optional design, not an assumed default.
- If implemented, it needs explicit lifecycle controls: list, status, max turns, timeout, kill, saved state, and cleanup.
- It should be validated in a project-local workflow before becoming a skill or cron pattern.

Failure mode:
- Resource leaks, stale context, forgotten cleanup, and confusing multiple worker histories.

### 4. Teams: agents talk directly to each other

The main agent defines roles and lets agents coordinate with each other through direct messages or a shared mailbox. The main agent becomes a supervisor instead of a step-by-step coordinator.

Use only when:
- coordination logic is too large for one parent agent
- subteams need to negotiate or exchange discoveries directly
- the system has strong observability and conflict controls

AI Agent mapping:
- This should remain experimental for AI Agent unless there is a validated project proving value.
- It requires cycle detection, deadlock timeouts, conflict handling, and clear reporting contracts.
- It is not appropriate as a default interactive chat-channel workflow because the user needs concise, verifiable results.

Failure mode:
- Agents can deadlock, talk past each other, edit the same files, or hide important state inside inter-agent conversations.

#### Same-harness subagents vs. cross-boundary opaque agents (A2A vs. MCP)

The four modes above assume subagents run inside one shared harness or trust domain. When collaboration crosses framework, service, or organizational boundaries, protocol architecture separates into two complementary open standards under the Linux Foundation ([A2A Protocol Specification](https://a2a-protocol.org/latest/specification/); [Linux Foundation A2A 2026 update](https://www.linuxfoundation.org/press/a2a-protocol-surpasses-150-organizations-lands-in-major-cloud-platforms-and-sees-enterprise-production-use-in-first-year)):

- **MCP（Agent ↔ Tool / Data）**：用于单一代理发现并调用结构化工具、资源与数据源，不负责跨不透明代理的多轮任务协商（2026-07-28 无状态请求模型与 OAuth 2.1 边界见 [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries)）。
- **A2A（Agent ↔ Opaque Agent）**：用于跨组织或异构框架的不透明外部代理之间通过 `AgentCard` 能力声明与标准化任务状态机交换消息和 `Artifact`，而无需暴露内部提示词、记忆或私有工具；A2A 官方博客于 2026-08-27 宣布项目加入 Linux Foundation 旗下的 **Agentic AI Foundation（AAIF）**（[公告](https://a2a-protocol.org/latest/blog/2026/08/27/a-new-chapter-for-a2a-joining-the-agentic-ai-foundation/)；[A2A v1.0](https://a2a-protocol.org/latest/whats-new-v1/)、[v1.0.1](https://github.com/a2aproject/A2A/releases) 与 [版本头互操作约束](https://agent2agent.info/docs/reference/interoperability/) 完整协议细节统一由 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms) 主维护）。

**[推论] 选型与跨代理委托安全门禁**：同一信任域内可由受控子代理完成的任务，优先保持同 Harness 的 Inline / Fan-out 模式；确需跨信任域接入外部代理时，网关层必须针对 [A2ABreak（ACSAC '26，arXiv:2609.10871v3）](https://arxiv.org/html/2609.10871v3) 基于 `37` 状态 / `76` 转移统一状态机模型揭示的 `11` 个新漏洞强制执行 `contextId` 主体绑定、多跳 RFC 8693 OBO 交集换票与远端 `Artifact` 不可信污点隔离（11 个漏洞细节与六参数选型矩阵见 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)，注入防御见 [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense)）。同时，Tallam（2026，[*Authorization Propagation in Multi-Agent AI Systems: Identity Governance as Infrastructure*](https://arxiv.org/html/2605.05440v1)）主张权限不得沿委托链累积（无提权），并追溯发起主体；CSA 将 2026-02-17 的 `cline@2.3.0` 事件归为提示注入驱动的 AI 代理混淆副手案例（该版本被下载约 `4,000` 次，约 8 小时后撤回；见 2026-11-03 修订的 [CSA Research Note](https://labs.cloudsecurityalliance.org/research/csa-research-note-ai-agent-confused-deputy-prompt-injection/)）。

## Production trade-off layer

AlphaSignal's [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) adds a second axis to this page. The Phil Schmid taxonomy asks how much lifecycle control the parent needs over subagents; the AlphaSignal taxonomy asks which production constraint dominates: cost/scale, latency, balanced control, or high-stakes accuracy.

Combined rule:
- Pick lifecycle mode from this page: inline, fan-out, pool, or team.
- Pick production topology from [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs): sequential, fan-out, supervisor-worker, or reflexive loop.
- Only adopt the more complex option when the workload has measured need for parallelism, routing/escalation, persistent state, or verification.

## AI Agent adoption order

AI Agent should use this adoption order:

1. **Inline subagent by default** for bounded independent work.
2. **Fan-out** only when parallelism or independent perspectives are real.
3. **Agent pool** only after a project-local validation proves persistent context improves outcomes more than it adds risk.
4. **Teams** only as a deliberate experiment with observability, timeout, conflict, and rollback controls.

This matches the existing AI Agent bias: prefer narrow skills, project-local validation, visible artifacts, and verifiable outputs before promoting a workflow into default behavior.

## Operating rules

- Start with the smallest orchestration mode that can work.
- Do not use persistent agents when a fresh subagent can return a verifiable result.
- Do not use fan-out for dependent tasks; split dependencies first or keep the parent in sequence control.
- Treat subagent outputs as claims until the parent verifies paths, URLs, command results, or tests.
- Match handoff context to role: continuation workers receive bounded verified evidence; independent reviewers and researchers receive clean task contracts without the parent's conclusion.
- Require explicit cleanup for anything persistent.
- Do not promote agent-pool or team patterns into cron or default skills without a real validation project.
- Keep direct agent-to-agent communication out of core workflows until deadlock, conflict, and audit controls exist.

## What uncertainty this solves

This page reduces one specific uncertainty: when a task feels complex, should AI Agent add more agents or improve decomposition?

The answer is usually decomposition first. More agents help only when they isolate context, run independent work in parallel, or preserve specialist state that would otherwise be expensive to rebuild.

It does not solve:
- correctness of subagent findings
- prompt quality
- tool permission safety
- file conflict resolution
- latency and cost control
- model capability limits

Those still require verification gates, project-local tests, and parent-agent synthesis.

## What this adds to the existing wiki

- Extends [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules) from “when to use subagents” to “which subagent lifecycle mode to use”.
- Complements [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types) by describing internal orchestration topology rather than external user interaction mode.
- Gives a conservative design rule: prefer one-shot delegation; use fan-out only for independent tasks (with sufficiency checked before final synthesis when applicable, see [agent-research-evidence-gate](/concepts/agent-research-evidence-gate)), and validate pools or teams before adoption.

## Evidence boundary for adoption

An earlier version cited a private search-workflow trial as validation. No publicly reproducible experiment supports that claim here, so it is not evidence for a universal default. Treat inline review, fan-out and persistent teams as design candidates: select them only when task independence, source risk and measurable coordination benefit justify the cost. Runtime or messaging changes still require the applicable authorization and target-system verification.

## Relations

- depends_on: [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [agent-context-engineering](/concepts/agent-context-engineering)
- related: [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [agent-ticketing-for-async-handoffs](/concepts/agent-ticketing-for-async-handoffs), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types), [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes), [ai-assumption-challenger-before-execution](/concepts/ai-assumption-challenger-before-execution), [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [ai-task-delegation-patterns-from-local-cloud-hybrid-llms](/concepts/ai-task-delegation-patterns-from-local-cloud-hybrid-llms), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms), [software-engineering-laws-teams](/concepts/software-engineering-laws/software-engineering-laws-teams)

