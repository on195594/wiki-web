---
title: Codex Agent Workflow Layering
created: 2026-04-17
updated: 2026-12-01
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
description: 说明 Codex agent 工作流中 prompt、计划、AGENTS、skills、MCP 和自动化的分层职责。
aliases:
  - codex-workflow-layering
  - Codex工作流分层职责
  - AGENTS与技能配置分层
verified_at: 2026-11-10
review_by: 2027-02-10
---

# Codex Agent Workflow Layering

## Summary
这页提炼 OpenAI 的 Codex best practices（[openai-codex-best-practices-2026-04-17](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/openai-codex-best-practices-2026-04-17.md)）：高质量 agent 工作流不是靠一次性 prompt magic，而是靠分层设计。单次任务目标放在 prompt，长期仓库规则放进 `AGENTS.md`，某类任务的方法沉淀成 skill，repo 外的实时上下文通过 MCP 接入，成熟后的稳定流程再交给 automation 调度。这样才能把“会写代码的助手”变成“可持续复用的工程代理”。

## Freshness scope

本页为混合知识：分层工程方法论可独立复用；文中所涉 Codex 的 `AGENTS.md` 发现链、`config.toml` 层级优先级与 `SKILL.md` 扫描预算已于 2026-11-10 对照官方文档完成核验（各节 `[!volatile]` 块仅作支撑分层职责的时点取证快照，不在库内充当完整配置手册镜像；现行参数语法直接查核官方文档），页面级 `verified_at` 仅代表本页引用的官方文档配置面已全部核对，不代表已完成本机客户端运行测试；Codeplain 案例保留为 2026-06-26 的行业报道参考。使用前按 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 检查关系及适用范围。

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
> verified_at: 2026-11-10
> review_by: 2027-02-10
> source: docs:https://learn.chatgpt.com/docs/agent-configuration/agents-md
>
> 当前官方文档说明 Codex 启动时先取全局指导（`CODEX_HOME`，默认 `~/.codex/`，其下优先 `AGENTS.override.md`，否则 `AGENTS.md`，只取首个非空文件），再沿项目根到当前工作目录逐层发现指令：每目录依次检查 `AGENTS.override.md`、`AGENTS.md` 和 `project_doc_fallback_filenames`，每目录至多取一个文件；没有项目根时只检查当前目录。文件按根到工作目录串接（默认总上限 `project_doc_max_bytes = 32 KiB`），较近目录的指导因出现在后面而覆盖先前指导，不是删除先前文件。此外，可在距离受治理代码最近的 `AGENTS.md` 中添加 `## Code Review Rules` 段落为 GitHub 代码审查定制规则，并可通过 `codex -c log_dir=./.codex-log` 在 `./.codex-log/codex-tui.log` 中审计实际加载的指令文件。此核验仅覆盖文档中的指令发现规则，不验证具体客户端是否正确加载、执行或遵守这些指令。

_As of: 2026-11-10 · Source: [官方文档：How Codex discovers guidance](https://learn.chatgpt.com/docs/agent-configuration/agents-md#how-codex-discovers-guidance)_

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
- 规则离当前目录越近，优先级越高

### 4. Config makes behavior consistent

> [!volatile]
> verified_at: 2026-11-10
> review_by: 2027-02-10
> source: docs:https://learn.chatgpt.com/docs/config-file/config-basic
>
> 官方 Config Basics 文档说明：Codex CLI 与 IDE 扩展共享同一配置层，优先级从高到低依次为 CLI flags / `--config`、受信任项目的 `.codex/config.toml`（从项目根到当前目录，越近越优先；未信任项目跳过 `.codex/` 层）、`--profile` 指定的 `~/.codex/<name>.config.toml`、用户级 `~/.codex/config.toml`、云端托管默认项、系统级 `/etc/codex/config.toml` 及内置默认项（组织级强制约束如禁用 `approval_policy = "never"` 或 `sandbox_mode = "danger-full-access"` 则通过独立的 `requirements.toml` 施加）。常用键包括 `model`（文档示例为 `"gpt-6.1-sol"`）、`approval_policy`（如 `on-request`、`never`，旧 `untrusted` 已退役）、`sandbox_mode`（如 `workspace-write`）、命名权限 profile（`:read-only`、`:workspace`、`:danger-full-access`）、`web_search`（默认 `"cached"`，可选 `"indexed"`、`"live"`、`"disabled"`；旧 `[features].web_search*` 布尔开关已弃用）、`personality = "none"`（省略内置风格指令；旧 `friendly` / `pragmatic` 与 `/personality` 命令已移除）、控制子进程环境变量过滤的 `[shell_environment_policy]`（默认拦截含 `KEY`、`SECRET`、`TOKEN` 的变量并支持 `filters` 规则）、Windows 沙箱设置（`[windows]` 配置 `sandbox` 传统回退与 `[features]` 中设置 `prefer_mxc = true` 优先 MXC）、`[features]` 表（如稳定开启的 `apps`、`goals`、`hooks`、`fast_mode`、`multi_agent`、`prefer_mxc`、`remote_plugin`、`shell_snapshot`、`shell_tool`、`unified_exec` 与默认关闭的 `memories`）以及 MCP 配置。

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
> verified_at: 2026-11-10
> review_by: 2027-02-10
> source: docs:https://learn.chatgpt.com/docs/build-skills
>
> 官方 Build Skills 文档说明：Codex skill 是包含必填 `SKILL.md`（需含 `name` 与 `description` frontmatter）及可选 `scripts/`、`references/`、`assets/`、`agents/openai.yaml` 的目录，采用渐进披露（初始列表默认最多占用模型上下文窗口的 2% 或 8,000 字符，可通过 `skills.max_context_tokens` 调整至最多 10,000 tokens）。`agents/openai.yaml` 支持配置 UI 展示（`interface`）、隐式触发策略（`policy.allow_implicit_invocation`，默认 `true`；设为 `false` 时仅响应显式 `$skill` 调用）与外部工具依赖（`dependencies.tools`，如 `streamable_http` MCP 服务）。本地发现路径涵盖仓库层 `.agents/skills`（从当前工作目录向上至仓库根）、用户层 `$HOME/.agents/skills`、系统管理层 `/etc/codex/skills` 与内置系统层（如 `$skill-creator`、`$skill-installer`）；可在 `~/.codex/config.toml` 中通过 `skills.config` 表数组（按 `path` 或 `name` 设 `enabled = false`）或 `[skills.bundled]`（`enabled = false`）非破坏性禁用技能，亦可将技能与 MCP 连接器打包为 **plugins** 分发。

当某类任务反复出现，而且你总在重复同一套 prompt、步骤或纠错逻辑时，它就应该升级成 skill。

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

The New Stack 对 Codeplain 的报道（[thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/thenewstack-codeplain-spec-driven-regenerative-code-2026-06-26.md)）补充了一个 AI coding 分层原则：当 AI 让代码生成变得便宜时，真正应该长期维护的可能不是生成出的实现代码，而是表达业务意图、约束和验收边界的 spec。实现代码更接近派生产物；spec、测试、接口契约和审查记录才是跨 agent、跨会话保留上下文的事实源。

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

