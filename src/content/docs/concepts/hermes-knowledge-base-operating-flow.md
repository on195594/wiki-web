---
title: Shared Wiki Operating Flow
created: 2026-04-16
updated: 2026-12-31
type: concept
tags:
  - agent
  - knowledge-base
  - workflow
  - note
sources:
  - repository:SCHEMA.md
  - concepts/wiki-ingestion-workflow.md
  - concepts/hermes-knowledge-architecture.md
  - docs:https://towardsdatascience.com/designing-a-persistent-knowledge-layer-that-refuses-to-guess/
  - https://www.anthropic.com/research/components-of-agent-memory
status: stable
source_policy: normative
description: 定义人类与 AI Agent 共享知识库从摄取、分类、编译、检索到维护的端到端运行流程。
aliases:
  - knowledge-base-operating-flow
  - agent-knowledge-base-operating-flow
  - 共享知识库端到端运行流程
  - 知识摄取编译与回写闭环
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# Shared Wiki Operating Flow

## Summary
这页把当前共享知识库流程压成一个可执行的端到端操作流：
人类或受授权的 AI Agent 都可以维护这条流程。输入先过公开准入，再被分类，再落到正确 artifact，随后进入 raw / 正式页面 / 检索 / 回写 / lint 的闭环。
目标是让知识库运行依赖文件化结构，而不是依赖越来越长的聊天上下文。

## The operating loop
当前知识库流程可以压成 6 步：
1. intake
2. classify
3. capture
4. compile
5. retrieve
6. maintain

## Step 1: intake
输入来源主要有四类：
- 链接
- PDF / 文档
- 一个值得长期保存的问题
- 一个需要持续扩展的主题

进入系统后，第一判断不是“怎么回答”，而是“它最终该落在哪一层”。

## Step 2: classify
分类规则：
- 稳定偏好 / 长期事实 -> `memory`
- 可复用方法 -> 项目 SOP 或 `skills`；公开操作指南可进 Wiki `operations/`
- 正式知识 -> `wiki`
- 正在执行的多步任务 -> `todo`
- 临时过程 -> `sessions / session_search`

memory、skills、历史检索等只在宿主支持且已获授权时使用，缺少能力不必补齐。

这一层的作用是先收窄接口，避免把所有东西都继续堆在对话里。

## Step 3: capture
只有已有 Wiki 写入授权、材料适合公开且允许保留时，才保存原始材料：
- URL -> `raw/articles/`
- PDF -> `raw/papers/`
- 会议/音视频整理 -> `raw/transcripts/`
- 附件/截图 -> `raw/assets/`

规则：
- 公开准入先于 raw；仓库规范与自有方法可以引用现有公开 owner，不伪造 raw 来源
- raw 不直接替代正式知识
- raw 支撑引文和证据回溯，不替代正式页的综合结论

## Step 4: compile
把 raw 或对话结论编译成正式页面时，优先并入现有主维护页，避免重复建页；目录分工、必填 frontmatter、链接与元数据同步细则统一见 [Schema 目录与 Frontmatter 规范](/schema#directory-roles)、[wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)、[hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards) 与 [维护操作指南](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md#safe-metadata-synchronization)。

编译闭环保留三条不可省略的边界：
- 公开边界与来源归属先于落盘，不把私有信息写入正式页或 `raw/`。
- 正文至少保留 `## Summary` 与两个可点击 `[[wikilinks]]`；涉及集中语义关系时维护 `## Relations`。
- 同步主题目录、`log.md`、`_meta/catalog.json`（及新增 `raw/` 的哈希清单），并通过 `wiki_maintain.py --check` 门禁。

## Step 5: retrieve
回答知识问题时，默认路径是：
- 先查相关 `wiki`，消费结论前执行 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 的 Freshness Gate；实时事实优先当前权威证据
- 用 `memory` 校准用户偏好与边界
- 必要时加载 `skills`
- 需要历史时查 `session_search`
- 本地不足时再读 `raw` 或外部资料
- 有长期价值、适合公开且已有写入授权时才回写 `wiki`

这一步的核心不是“搜到答案”，而是避免重复从零构建答案。

## Step 6: maintain
知识库维护与门禁遵循 [hermes-wiki-lint-and-health-check-standards](/concepts/hermes-wiki-lint-and-health-check-standards) 与 [维护操作指南](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md)（索引、日志与清单同步规则见 [Schema](/schema#lifecycle-and-review-retention)）。
- 稳定流程可作为 skill 候选，稳定事实可作为 memory 候选；只有宿主支持、满足准入且已有相应写入授权时才晋升。

## Minimal working path
最小可运行路径可以记成一句话：
授权与公开准入 -> 输入分类 -> 保存合格 raw 或引用现有来源 -> 编译正式页 -> 同步主题目录/log，按需更新任务首页 -> 以后优先从 wiki 检索。

## Anti-patterns
- 已授权维护且符合公共准入的可复用结论只留在聊天中
- 只堆 raw，不生成正式页面
- 只写页面，不同步主题目录/log，或把完整清单和页数计数重新堆回任务首页
- 已有 skill 仍然反复临场发挥
- 对稳定知识反复从零外搜，却不检查已有 Wiki；实时核验需求除外
- 把 session 历史误当成正式知识层

## Why this flow works (System-of-Record write separation & offline reconciliation)
这套流程的关键价值在于：
- **把模糊输入尽快收敛成结构化资产，但严格区分“回答一次问题”与“改写持久知识库”的风险等级**：正如 [Designing a Persistent Knowledge Layer That Refuses to Guess](https://towardsdatascience.com/designing-a-persistent-knowledge-layer-that-refuses-to-guess/) 所指出，一次错误的聊天回答只影响单次会话，而一篇错误的正式概念页会持续污染后续所有基于它的推理。因此，本流程在架构上强制执行**读写与审批分离（Proposal vs. Commit Gate）**：`raw/` 原始证据层保持只读不可变（SHA-256 指纹校验），公开边界裁剪在入库最前端执行（防止合成后的正式页泄露私有上下文），而正式层的写入必须以可审计的最小补丁（Patch）形式通过确定性门禁。
- **在线记录，离线复核**。[Anthropic 的案例](https://www.anthropic.com/research/components-of-agent-memory)中，智能体曾记反游戏地标的方位，还曾在 LAB 任务首轮建库时留下 `9` 条悬空链接。执行 Step 6 时，先用健康检查找出断链并确认目标页，再对照已归档的原始材料或发布页核实事实。修复链接只能恢复访问，事实偏差仍需逐项纠正。
- **用更窄的接口替代无边界上下文，让知识库依赖 durable artifacts 而非易腐的聊天记忆**。

## Relations

- depends_on: [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)
- related: [hermes-wiki-lint-and-health-check-standards](/concepts/hermes-wiki-lint-and-health-check-standards), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)

