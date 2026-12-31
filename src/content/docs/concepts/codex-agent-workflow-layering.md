---
title: Codex Agent Workflow Layering
created: 2026-04-17
updated: 2026-12-26
type: concept
tags:
  - agent
  - llm
  - mcp
  - automation
  - workflow
  - configuration
  - tool
sources:
  - docs:https://learn.chatgpt.com/docs/agent-configuration/agents-md
  - docs:https://learn.chatgpt.com/docs/config-file/config-basic
  - docs:https://learn.chatgpt.com/docs/build-skills
  - raw/articles/openai-codex-best-practices-2026-04-17.md
  - raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md
status: stable
volatility: high
description: 区分 Codex 的单次任务、仓库规则、配置、技能与自动化职责，按文档快照排查指令发现、配置优先级和技能加载。
aliases:
  - codex-workflow-layering
  - Codex工作流分层职责
  - AGENTS与技能配置分层
verified_at: 2026-11-10
review_by: 2027-02-10
---

# Codex Agent Workflow Layering

## Summary
单次目标和验收条件写进 prompt，长期规则留在 `AGENTS.md`，重复方法沉淀为 skill，需要外部上下文时再接入 MCP，流程稳定后再考虑自动化。依据是 [Codex 最佳实践摘录](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/openai-codex-best-practices-2026-04-17.md)，2026-04-17 是采集日期，原文发布日期未记录。

**排查配置时分三步。** 先看第 3 节的[指令发现范围](https://learn.chatgpt.com/docs/agent-configuration/agents-md)，再看第 4 节的[配置与项目信任](https://learn.chatgpt.com/docs/config-file/config-basic)，最后看第 7 节的[技能发现与启用](https://learn.chatgpt.com/docs/build-skills)。下文保留文档快照，不能直接推定目标版本的默认值和实际加载结果。

## Freshness scope

2026-12-26 对照官方文档核对以下指令、配置与技能发现行为，未对每个客户端实测。Codeplain 案例仍是 2026-06-26 的行业报道。

## Layer model
### 1. Prompt defines the current task
prompt 的职责是把这一次要做什么说清楚。

推荐最小结构：
- Goal
- Context
- Constraints
- Done when

它解决的是当前任务的边界，而不是长期规则或团队规范。

### 2. Planning reduces ambiguity before execution
复杂、多步、需求还没讲清的任务，不应该直接进入编码。

先 plan 的价值在于：
- 先补上下文
- 先暴露歧义
- 先收敛完成标准
- 降低返工率

如果任务还处在“方向模糊、约束不清、步骤未拆开”的阶段，就应优先走 plan，而不是继续堆 prompt。

### 3. AGENTS.md stores durable repo rules

> [!volatile]
> verified_at: 2026-12-26
> review_by: 2027-02-10
> source: docs:https://learn.chatgpt.com/docs/agent-configuration/agents-md
>
> 先读全局指导，再从项目根走到工作目录。每个项目目录依次查 `AGENTS.override.md`、`AGENTS.md` 和配置的回退文件，最多选一个。不同层按顺序拼接，较近指导优先；项目文档默认合计上限 32 KiB。没有项目根时只查当前目录的项目指导。

`AGENTS.md` 负责承载仓库级长期规则，例如：
- 关键入口与非标准目录边界（避免堆砌完整静态目录树概览，实证边界见 [repository-level-code-intelligence-layer](/concepts/repository-level-code-intelligence-layer)）
- build / test / lint 命令
- 工程约定
- 禁止事项
- done 定义与验证要求

它本质上是 repo 级 agent README，不适合塞入频繁变化的数据、一次性需求或过长的任务说明。

核心原则：
- 短而准，比长而空更有用
- 同类错误重复出现时再补规则
- 比较仓库规则优先级时，先确认文件在本次发现链内，相关文字也没有被读取上限截断。更深子目录的文件不一定进入了当前工作目录的指令链。

### 4. Config makes behavior consistent

> [!volatile]
> verified_at: 2026-12-26
> review_by: 2027-02-10
> source: docs:https://learn.chatgpt.com/docs/config-file/config-basic
>
> 配置默认值从高到低为：命令行覆盖、受信任项目配置（近目录优先）、指定的 profile、用户配置、工作区下发的云端默认值、系统配置、内置默认值。强制要求另行限制可用值，不能靠更高优先级的默认配置绕过。

很多“模型表现不好”的问题，其实是配置问题，例如：
- 工作目录不对
- 权限不够
- sandbox 太松或太紧
- 默认模型或 reasoning effort 不合适
- 缺少外部连接器

因此，`config.toml`、approval policy、sandbox mode、profiles、MCP setup 不是附属品，而是一致性层。

### 5. Verification is part of the workflow
Codex 不应该只生成代码，还应被明确要求去：
- 写或更新测试
- 跑相关检查
- 验证行为是否符合预期
- 审查 diff 中的 bug、回归与风险模式

如果没有把验证要求写进 prompt 或 `AGENTS.md`，agent 往往只完成“生成”，而不是完成“交付”。

### 6. MCP connects external live context
当关键上下文不在 repo 里，或数据是动态变化的，就不应靠人工复制粘贴。

MCP 更适合：
- GitHub / CI / 工单 / 监控 / 文档平台
- 会变化的环境状态
- 需要直接调用工具而不是只读静态说明的场景

MCP 的职责是提供外部实时能力，不负责定义规则、方法或调度。

### 7. Skills package repeatable methods

> [!volatile]
> verified_at: 2026-12-26
> review_by: 2027-02-10
> source: docs:https://learn.chatgpt.com/docs/build-skills
>
> `SKILL.md` 仍须有 `name` 和 `description`。但从 Codex CLI 0.176.0 起，模型初始列表默认只有名称与位置，选中后再读正文。若任务关键词只在描述中，优先用 `$技能名` 显式指定；`allow_implicit_invocation: false` 禁止隐式调用。初始列表默认上限为上下文的 2%，仅在窗口大小未知时回退到 8,000 字符。

重复出现且验证路径稳定的任务才值得做成 skill。命名要让任务本身可被识别；不要指望加长描述就能改善默认发现。

skill 适合承载：
- 明确输入/输出
- 固定执行步骤
- 配套脚本、模板、检查单
- 某一类工作的 SOP

也就是：`AGENTS.md` 写“平时怎么做事”，skill 写“这类事具体怎么做”。

### 8. Automations schedule stable workflows
automation 不负责设计方法，只负责按时间和环境调度已经成熟的方法。

适合自动化的前提是：
- 输入模式稳定
- 输出预期稳定
- 人工纠偏需求低
- 已经人工跑顺多次

因此更合理的顺序是：
- 先手动跑通
- 再做 skill
- 最后再做 automation

## Decision rules
### When to use AGENTS.md
如果问题是“这个仓库里 agent 平时该遵守什么规则”，放 `AGENTS.md`。

### When to use a skill
如果问题是“这类任务以后都按这套方法做”，做成 skill。

### When to use MCP
如果问题是“agent 需要连接 repo 外部系统，读取实时数据或执行工具动作”，用 MCP。

### When to use automation
如果问题是“这件事已经稳定了，希望定时自动跑”，用 automation。

## Practical operating order
更稳的落地顺序通常是：
1. 写最小可用的 `AGENTS.md`
2. 为一个高频任务建立 skill
3. 只接入 1 到 2 个最有价值的 MCP
4. 等流程稳定后再做 automation

这条顺序的本质是先固化规则，再固化方法，再接入外部能力，最后才做调度放大。

## Spec layer before generation layer

The New Stack 对 Codeplain 的报道（[thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md)）补充了一个 AI coding 分层原则：当 AI 让代码生成变得便宜时，真正应该长期维护的可能不是生成出的实现代码，而是表达业务意图、约束和验收边界的 spec。实现代码更接近派生产物；spec、测试、接口契约和审查记录才是跨 agent、跨会话保留上下文的事实源。

AI Agent 对这篇文章的采纳边界：
- 对中等以上 AI 编程任务，先按项目现有方法将需求收敛为可验证 contract，再派生 plan、tests、subagent/coding-agent 任务和 code review。
- 当逻辑或行为需要变更时，优先修改 spec / acceptance criteria / project doc，再让 agent 生成或修改实现；不要把连续手工补丁当成最终来源。
- “代码可再生”不是默认行为。数据库迁移、生产配置、凭证、安全策略、不可逆操作和性能敏感边界仍需要显式审查、测试和回滚。
- Codeplain / Plain / plain-forge 是行业案例，不是 AI Agent active skill、runtime、MCP 或 cron 的直接推广授权。

## Common mistakes
- 把长期规则继续塞在 prompt 里，而不是迁移到 `AGENTS.md`
- 在多步复杂任务上跳过 planning
- 让 AI 在模糊需求上连续补丁实现代码，而没有回写 spec、验收标准或设计意图
- 还没稳定就急着自动化
- 一开始把所有外部工具都接入，导致复杂度失控
- 只让 agent 生成代码，不要求验证和审查
- 一个线程长期混装多个任务，导致上下文膨胀

## Relationship to repository intelligence

[repository-level-code-intelligence-layer](/concepts/repository-level-code-intelligence-layer) adds a repo-analysis layer beneath `AGENTS.md`: durable repo rules should stay short and focus on non-standard conventions and verification commands rather than bloated static repository overviews (see the 2026 `AGENTS.md` empirical boundaries maintained on that page), while indexed structure, semantic dependency graphs, and denoised Git co-change signals supply task-scoped context on demand.

## Relations

- depends_on: [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)
- related: [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [claude-code-practical-workflow-tips](/concepts/claude-code-practical-workflow-tips), [repository-level-code-intelligence-layer](/concepts/repository-level-code-intelligence-layer), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)

