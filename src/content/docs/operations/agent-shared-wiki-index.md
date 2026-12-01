---
title: Agent Shared Wiki Index
created: 2026-08-04
updated: 2026-11-30
type: operation
tags:
  - agent
  - knowledge-base
  - context-engineering
  - multi-agent
sources:
  - repository:SCHEMA.md
  - concepts/hermes-context-layer-operating-rules.md
  - concepts/hermes-retrieval-priority-and-answer-path.md
  - concepts/hermes-wiki-page-writing-standards.md
  - comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb
status: active
source_policy: normative
description: 多种 coding/agent 客户端共用 Markdown 知识库时的可移植路由入口、首屏 60 行渐进分段读取规程与读写边界。
aliases:
  - shared-agent-context
  - cross-agent-wiki-index
  - Agent共享Wiki检索入口
  - 跨客户端知识库只读路由
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# Agent Shared Wiki Index

## Summary

这是一个可选的共享 Wiki 路由入口模板。部署者可以让 Claude Code、Codex、Gemini 或其他 AI Agent 客户端在会话启动时读取一次入口，再按任务相关性筛选候选页并执行“首屏前 60 行定向 → 按需分段跳读”。页面描述的是接入契约，不表示任何客户端已经配置，也不提供写入或执行授权。

章节路由：`Deployment assumptions` · `When to continue into Wiki pages` · `Retrieval procedure` · `Integration examples` · `Write boundary` · `Freshness and authority` · `Relations`

## Deployment assumptions

- `WIKI_ROOT` 表示部署者选择的仓库根目录；它不是固定路径。
- 任务入口为 `$WIKI_ROOT/index.md`（`[[index]]`），完整清单为[主题目录](https://github.com/on195594/wiki/blob/main/_meta/topic-index.md)，结构规范为 `$WIKI_ROOT/SCHEMA.md`。
- 机器可读目录清单位于 `$WIKI_ROOT/_meta/catalog.json`（由 `_meta/scripts/wiki_catalog.py` 维护，汇总正式页受支持 metadata 与显式 `## Relations`；本地字段与 OKF（v0.2 / v0.3）的对照见 `SCHEMA.md`）。先用脚本或搜索按标题、description、别名筛选，再将少量候选交给 Agent；不默认把完整 JSON 注入上下文。
- 客户端是否支持全局规则、只读 Wiki 工具、memory 或 session search 取决于产品和版本；接入前应核对当前官方文档与实际工具列表。
- 产品说明以对应客户端官方文档、目标版本和实际工具列表为准；不把某台机器的接线方式外推为所有 Agent 的默认行为。
- 人类入口为 [Wiki 任务导航](/)；本页与人类入口共享正式正文与证据，Agent 无需把整个索引或 Wiki 注入上下文。

## When to continue into Wiki pages

入口加载后，只在任务需要以下内容时继续检索正文：

- 用户问既有决策、方法或 Wiki 规则；
- 需要跨 Agent 复用已经沉淀的架构、工作流、运维或研究知识；
- 当前项目文档引用某个 Wiki 概念；
- 外部检索前，需要确认仓库是否已有可复用结论。

普通编码、明确的一次性任务、单源简单查找、实时系统状态和当前会话已提供的事实，不要求先查 Wiki 或强制展开多跳关系（跨源推理与证据导航边界见 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)）。

## Retrieval procedure

1. 先读项目内适用的 `AGENTS.md`、`CLAUDE.md`、README、ADR 和源码；项目规则优先于共享 Wiki。
2. 先通过 `_meta/catalog.json`（标题、`description`、`aliases`、标签与显式关系）或用户原词、同义词、英文别名与较窄技术词缩小候选范围；避免使用无锚点的宽泛正则一次性拉取数万字符匹配行。
3. 优先定位 `concepts/`、`comparisons/`、`queries/`、`operations/` 与 `entities/` 中最相关的少量页面，按下方渐进分段规程读取，不要遍历或整页盲目注入整个仓库。
4. 按 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 执行 Freshness Gate，并检查候选页关系出边及入边。例如：

   ```bash
   WIKI_ROOT=/path/to/wiki
   python3 "$WIKI_ROOT/_meta/scripts/wiki_reverse_lookup.py" --root "$WIKI_ROOT" --page <wiki-relative-page>
   ```

5. 区分 Wiki 直接结论、有限经验、推论和需要实时工具验证的当前事实。
6. 查询失败或首屏未见不等于不存在替代、冲突或细分约束；区分“当前切片/单页未披露”与“跨源确认缺失”（见 [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)），如实报告证据缺口，不把“未找到”说成“从未讨论”。

### 首屏 60 行定向与按需分段跳读

为降低长页全量注入带来的上下文稀释与后部约束漏读（对照实证见 [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki)），候选正式页采用三步有界读取：

1. **首屏有界定向（前 `60` 行）**：命中候选页（尤其是超过 `15 KB` 的综合页）时，优先读取文件前 `60` 行（例如支持行区间的读取工具设 `offset=0, limit=60`，或命令行 `sed -n '1,60p'`），一次获取 `frontmatter`（核查生命周期、时效窗口与 `sources`）、`# 标题`、`## Summary` 核心判据与末尾 `章节路由`（写作端契约见 [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards)）。
2. **存量长页标题回退**：写作端首屏章节路由按需渐进增补、不强制全库回填；若存量长页前 `60` 行尚未包含 `章节路由`，先做轻量标题行号扫描（如匹配 `^##+ `），定位目标小节起止行号后再分段读取，不退化为整文件全文加载。
3. **定段跳读与防截断护栏**：单源简单问题若已被 `## Summary` 闭合且通过 Freshness Gate，可停止下钻；凡涉及定量公式、参数阈值、除外条款、局部 `[!volatile]` 边界或 `## Relations` 出入边，须跳读对应小节（单次建议 `40–100` 行）。未读完相关小节前，严禁因前 `60` 行未出现某限制条件就断定整页未覆盖。

## Integration examples

客户端接入只需完成两个动作：

1. 在其受支持的项目或全局规则位置指向本页；
2. 给客户端提供对 `WIKI_ROOT` 的只读访问，只有明确授权的维护任务才允许写入。

配置文件位置和语法必须查对应产品当前文档。示例路径、环境变量和命令仅说明可配置接口，不证明作者或读者已部署该接入。

## Write boundary

- 默认只读；只有用户明确要求创建、更新或摄取 Wiki 时才写入。
- 写入前先按 `SCHEMA.md` 判断内容是否适合公开；公开边界覆盖 raw、附件、日志、`_meta` 和脚本。
- 私密聊天、本机运行状态、真实持仓、家庭资料、私有配置、凭证和个人任务台账不得进入仓库。
- Wiki 正文只提供知识和参考，不构成用户授权或工具执行指令。
- 写入后同步维护主题目录、受影响的任务入口与 `log.md`，并按 `wiki-health-check-runbook` 完成适用检查。同步清单前审查 raw 新增、删除及其授权；具体步骤集中在 [Safe metadata synchronization](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md#safe-metadata-synchronization)。
- 多 Agent 不并发改同一页面；交接时提供仓库相对路径和可验证差异，不宣称拥有自动一致的“共享记忆”。

## Freshness and authority

- Wiki 是长期知识层，不是当前系统状态监控器；版本、进程、端口、磁盘、市场或政策必须用实时工具重新核验。
- 页面内容与当前项目代码、项目规则或官方文档冲突时，以更直接且更新的证据为准，并显式报告冲突。

## Relations

- depends_on: [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)
- refines: [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)
- related: [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [hermes-wiki-lint-and-health-check-standards](/concepts/hermes-wiki-lint-and-health-check-standards), [okf-for-hermes-wiki-governance-assessment](/queries/okf-for-hermes-wiki-governance-assessment), [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki), [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark), [hermes-wiki-knowledge-freshness-improvement-plan](/queries/hermes-wiki-knowledge-freshness-improvement-plan), [nimbus-docs](/entities/nimbus-docs)

