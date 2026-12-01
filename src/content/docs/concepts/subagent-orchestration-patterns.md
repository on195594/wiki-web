---
title: Subagent Orchestration Patterns
created: 2026-05-07
updated: 2026-12-01
type: concept
tags:
  - agent
  - subagent
  - multi-agent
  - orchestration
  - workflow
  - governance
sources:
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
  - https://github.com/a2aproject/A2A/releases
  - https://agent2agent.info/docs/reference/interoperability/
  - https://arxiv.org/html/2609.10871v1
  - concepts/mcp-stateless-architecture-and-authorization-boundaries.md
  - comparisons/agent-tool-and-interoperability-paradigms.md
status: stable
volatility: medium
review_by: 2027-01-24
description: 分类 subagent 编排中的 inline、fan-out、pool、team 及跨边界 A2A v1.0.1
  不透明代理协作模式，结合单 Agent 基线、角色上下文交接、Bernstein 并发不交条件与 A2ABreak 委托隔离门禁。
aliases:
  - subagent-patterns
  - 子代理编排模式
  - 并发分片与跨边界委托模式
verified_at: 2026-11-02
---

# Subagent Orchestration Patterns

## Summary

Subagent orchestration should be chosen by lifecycle complexity, not by how impressive the architecture sounds. The useful ladder is: one-shot subagent calls, parallel fan-out, persistent agent pools, and direct agent teams. AI Agent should default to the simplest mode that gives isolation and verifiable output, then only move up the ladder when the task has real concurrency or stateful-collaboration needs.

This page synthesizes Phil Schmid's 2026 article [philschmid-subagent-patterns-2026-05-05](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/philschmid-subagent-patterns-2026-05-05.md) into AI Agent operating knowledge, and is complemented by AlphaSignal's benchmark-oriented trade-off analysis ([alphasignal-agent-orchestration-patterns-2026-05-05](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/alphasignal-agent-orchestration-patterns-2026-05-05.md), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs)). It complements [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), which says when to use subagents, and [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types), which classifies external coding-agent interaction modes.

章节路由：`Core pattern` · `Single-agent first escalation rule` · `Four orchestration modes` · `Production trade-off layer` · `AI Agent adoption order` · `Operating rules` · `What uncertainty this solves` · `What this adds to the existing wiki` · `Evidence boundary for adoption` · `Relations`

## Core pattern

The core question is: **how much lifecycle control does the main agent need over its subagents?**

- If the subtask is independent and returns one result, use an inline subagent call.
- If several independent subtasks can run at once, use fan-out and gather results.
- If a specialist needs memory across multiple exchanges, use a persistent agent pool.
- If coordination itself exceeds what the main agent can manage, only then consider an agent team with direct inter-agent messaging.

Each step increases infrastructure burden, context risk, observability difficulty, and required model capability.

## Single-agent first escalation rule

GPT Central's 2026 guide [gptcentral-ultimate-guide-building-ai-agents-2026-06-05](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/gptcentral-ultimate-guide-building-ai-agents-2026-06-05.md) adds a useful pre-orchestration rule: before adding subagents, first decide whether the task needs an agent at all, then maximize the simplest single-agent design.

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

[nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md)（Yubin Kim 等，2026，*Nature Machine Intelligence* 8, 1157–1172，[DOI 10.1038/s42256-026-01268-y](https://www.nature.com/articles/s42256-026-01268-y)，预印本 [arXiv:2512.08296](https://arxiv.org/abs/2512.08296)）在匹配提示词、工具与算力预算的条件下横评了 3 个模型家族、5 种架构与 6 个基准共 260 种配置，提供了更严格的升级前置条件：多智能体协作并不天然优于单 Agent；任务可分解性与协调瓶颈影响收益，不能只按名义任务难度或团队人数选型。`[推论]` 独立可验证性可作为工程上的附加门槛；随着单 Agent 基线能力增强，多 Agent 协作的边际净收益可收窄甚至反转为负，可用以下示意账本表达（不是论文给出的效用估计器）：
$$\Delta U_{\text{multi}}(k) = U_{\text{collab}}(k) - U_{\text{single}} - C_{\text{coord}}(k) - L_{\text{corr}}(c_{\text{err}}, k)$$
各项须换算为同一效用口径且避免重复计入损耗；只有实测净收益为正且满足权限与验证边界时才考虑升级。这里 $C_{\text{coord}}(k)$ 为跨代理通信、上下文压缩与合并开销，$L_{\text{corr}}(c_{\text{err}}, k)$ 为同源误差相关系数 $c_{\text{err}}$ 导致的共模错误放大损耗（参见 [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes)）。弱耦合、可独立核验的子任务才适合 fan-out；强顺序依赖或共享可变状态的任务通常不应拆分为多代理。

[推论] AI Agent rule: establish the single-agent baseline, identify a real bottleneck, confirm genuine parallelism, define merge and verification criteria, then run a small comparison. Agreement among similar agents is not independent evidence; parent-level evidence review remains mandatory.

The paper's numerical threshold, benchmark deltas, and coordination multipliers are source-specific observations, not AI Agent defaults. [推论] This update is a slimming rule: do not create a multi-agent workflow, pool, team, or router without local evidence that the gain exceeds communication, context, latency, and error-propagation costs.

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

The lifecycle mode and the context-handoff mode are separate decisions. [langchain-organizing-context-multi-agent-harness-2026-09-08](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/langchain-organizing-context-multi-agent-harness-2026-09-08.md) proposes full-context forks (`mode: "fork"`) for workers that continue a supervisor's diagnosis and isolated contexts (`mode: "isolated"`) for reviewers and self-contained researchers. `[推论]` Treat this as a role-first decision, not a measured optimum: independent reviewers and self-contained researchers receive isolated task context without the parent's expected conclusion. For continuation workers, compare evidence rediscovery cost, anchoring risk and duplicated history, then prefer a bounded evidence packet; a full fork is optional only when the history itself is necessary evidence and sharing it is authorized. If roles overlap, preserve the independent-review boundary or split the roles rather than silently selecting a mode.
Without assuming that AI Agent exposes a literal fork mode, preserve the useful distinction with the smallest existing mechanism:

- **Continuation worker / fixer**: include a bounded evidence packet containing the verified diagnosis, exact paths or SHAs, prior decisions, failing check, constraints and expected artifact. Do not make it rediscover facts the parent has already verified.
- **Independent reviewer / verifier**: provide the frozen diff or artifact, acceptance criteria and necessary project rules, but omit the parent's reasoning and expected conclusion to reduce anchoring; shared models, training or evidence can still correlate errors ([ai-assumption-challenger-before-execution](/concepts/ai-assumption-challenger-before-execution)).
- **Self-contained researcher**: provide the question, source standard and output contract only; this keeps parallel fan-out from duplicating irrelevant history.
- **Memory-oriented child**: use only when the conversation itself is necessary evidence, and retain AI Agent's existing privacy, layer-routing and explicit write-authorization boundaries.

Prompt-cache savings are a possible property of LangChain's full fork, not a AI Agent default. Add a fork-like runtime only after a real workload shows repeated rediscovery that bounded evidence packets cannot solve and a comparison measures quality, latency and token cost.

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

#### Context isolation is not execution isolation (Bernstein's disjoint state conditions)

[langchain-paid-media-agent-2026-09-13](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/langchain-paid-media-agent-2026-09-13.md) reports two concrete parent-worker failures. Two platform workers had separate context windows but wrote to the same report path and shared one `done` flag; the first completion could make the second stop without an artifact. Another worker could not determine whether PDF rendering had succeeded, repeatedly inspected files and eventually tried to rebuild the PDF. (The same report also notes that moving deterministic data aggregation from in-context LLM reasoning—`3.9M` input tokens, `1,112s`, `>$3`—to Python execution cut runtime to `85s` and cost by `~40x`, while progressive 3-step tool discovery reduced first-turn tool context from `~38,000` to `~12,000` tokens across 60 runs.)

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
- It is not appropriate as a default Telegram workflow because the user needs concise, verifiable results.

Failure mode:
- Agents can deadlock, talk past each other, edit the same files, or hide important state inside inter-agent conversations.

#### Same-harness subagents vs. cross-boundary opaque agents (A2A vs. MCP)

The four modes above assume subagents run inside one shared harness or trust domain. When collaboration crosses framework, service, or organizational boundaries, protocol architecture separates into two complementary open standards under the Linux Foundation ([A2A Protocol Specification](https://a2a-protocol.org/latest/specification/); [Linux Foundation A2A 2026 update](https://www.linuxfoundation.org/press/a2a-protocol-surpasses-150-organizations-lands-in-major-cloud-platforms-and-sees-enterprise-production-use-in-first-year)):

- **MCP（Agent ↔ Tool / Data）**：用于单一代理发现并调用结构化工具、资源与数据源，不负责跨不透明代理的多轮任务协商（2026-07-28 无状态请求模型与 OAuth 2.1 边界见 [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries)）。
- **A2A（Agent ↔ Opaque Agent）**：用于异构、不透明的外部代理之间通过标准化能力声明与任务生命周期交换消息和产物，而无需共享内部提示词、记忆或私有工具。[A2A v1.0](https://a2a-protocol.org/latest/whats-new-v1/)（及 [v1.0.1](https://github.com/a2aproject/A2A/releases)）将 `spec/a2a.proto` 确立为唯一规范事实源，统一多模态 `Part`（`text / raw / url / data`），在 `/.well-known/agent-card.json` 发布支持 RFC 8785 JCS + RFC 7515 JWS 签名的 `AgentCard`，并定义 9 态 `TASK_STATE_*` 状态机（含可恢复中断态 `TASK_STATE_INPUT_REQUIRED` 与 `TASK_STATE_AUTH_REQUIRED`；工程联调需显式携带 `A2A-Version: 1.0` 头，否则服务端会静默回退至不兼容的 `v0.3` 语义，见 [A2A Interop](https://agent2agent.info/docs/reference/interoperability/)）。

**[推论] 选型与跨代理委托安全门禁**：凡同一信任域内可由受控子代理或窄工具完成的任务，优先停留在同 Harness 的 Inline / Fan-out 模式，不引入跨进程 A2A 通信开销（全维选型矩阵见 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)）。一旦接入跨边界外部代理，针对形式化安全审计 [A2ABreak（ACSAC '26，arXiv:2609.10871v1）](https://arxiv.org/html/2609.10871v1) 在 37 态状态机中检出的 11 类符合规范却可被利用的漏洞，网关层必须强制补齐三条边界：（1）将 `contextId` 与发起主体身份强绑定，阻断跨客户端多轮上下文注入；（2）跨多跳委托链（`A → B → C`）强制采用 RFC 8693 OBO 令牌交换，同时保留原始用户 `sub` 与代理链 `act` 声明以收窄交集权限；（3）不将 `AgentCard` 的 JWS 域名签名等同于技能无投毒背书，将远端返回的 `Message` 与 `Artifact` 一律视为不可信外部输入（参见 [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense)）。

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
- related: [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types), [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes), [ai-assumption-challenger-before-execution](/concepts/ai-assumption-challenger-before-execution), [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [ai-task-delegation-patterns-from-local-cloud-hybrid-llms](/concepts/ai-task-delegation-patterns-from-local-cloud-hybrid-llms), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)

