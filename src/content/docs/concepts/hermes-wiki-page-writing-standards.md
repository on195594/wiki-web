---
title: Wiki Page Writing Standards
created: 2026-04-16
updated: 2026-11-30
type: concept
tags:
  - agent
  - knowledge-base
  - workflow
  - configuration
  - note
sources:
  - repository:SCHEMA.md
  - docs:https://diataxis.fr/
  - raw/articles/anthropic-components-of-agent-memory-2026-11-07.md
  - comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb
status: stable
description: 定义 AI Agent wiki 正式页面的命名、frontmatter、结构（含超 15 KB
  长页首屏章节路由契约）、wikilinks、Relations 和质量检查规则。
aliases:
  - page-writing-standards
  - wiki-writing-standards
  - agent-wiki-page-writing-standards
  - Wiki正式页写作规范
  - 知识页结构与关系声明标准
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# Wiki Page Writing Standards

## Summary
AI Agent wiki 页面不是随手笔记，而是正式知识资产。
写作规范的目标是让公共页面脱离作者私有环境仍可读、可链接、可维护、可增量更新，并能被后续回答直接复用。

本页服务人类与 AI Agent 两类读者：人类从摘要、解释、例子和下一步理解内容，Agent 利用同一正文及 metadata 定位与取证。文档按读者任务区分解释、操作指南和参考，不要求为每种读者复制页面；这一组织思路参考 [Diátaxis](https://diataxis.fr/)，本仓库的具体约定以 `SCHEMA.md` 为准。

## Canonical principle
一篇合格页面至少要满足：
- 主题明确
- 结构统一
- frontmatter 完整
- 至少有 2 个有效 wikilinks
- 能持续更新
- 不等于原始资料，也不等于聊天记录

## File naming
- 文件名使用小写英文加连字符
- 不用空格，不用中文文件名
- 新文件名应直接表达主题；历史 `hermes-*` 路径保留兼容，通用主题使用中性标题和索引显示名

中性命名示例：
- `agent-context-engineering.md`
- `wiki-ingestion-workflow.md`
- `agent-development-lifecycle.md`

## Frontmatter
必填字段、枚举、可选 metadata 及其校验规则只在 `SCHEMA.md` 的 Frontmatter 一节维护，本页不复述。写作时注意：
- `type` 与所在目录职责一致；`status` 只表达生命周期，日期写进 `updated`、`review_by` 或正文
- 修改日期时只编辑页面首个 frontmatter，不替换正文或代码块中的示例日期
- `description` 一句话说明页面用途，帮助 Agent 路由，不能替代 `## Summary`；`aliases` 只放少量高价值同义词，不得重复页面自身文件名（slug）或与 `SCHEMA.md` 已登记标签冲突

## Recommended structure
推荐默认结构：
1. `## Summary`
2. 主体内容（按层次分节）
3. `## Practical checklist` 或 `## Decision rules`（如适用）
4. `## Anti-patterns`（如适用）
5. `## Relations`（需要集中表达页面关系时）

最少也要有：摘要、主体结构、关联链接。

### 超 15 KB 长页的首屏路由契约（按行读取预算优化）

参照 [anthropic-components-of-agent-memory-2026-11-07](https://github.com/on195594/wiki/blob/571a44f46e22326d11ed28ebc5b3cb9c97448637/raw/articles/anthropic-components-of-agent-memory-2026-11-07.md)、[managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki) 与 [Anthropic `knowledge-wiki` 首屏阅读成本规程](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb)（`STEERING` 第 6 条与 `ANALYST_SYSTEM` 前 60 行定位路径），当新建或实际大修后的正式页超过 `15 KB` 时，应将 `frontmatter + # 标题 + ## Summary` 收敛在文件前 `60` 行以内，方便人类首屏扫读与 Agent 单次有界读取（如 `offset=0, limit=60`）按需下钻：
- **核心判据与边界前置**：在 `## Summary` 中直接给出当前有效结论、关键定量阈值，以及正文若包含的未决冲突（`CONFLICT`）或局部时效限制提示，避免读者为确认适用前提通读全文。
- **末尾单行章节路由**：在 `## Summary` 末尾附独立段落**页内章节路由行**（统一以 `章节路由：` 开头，不用列表圆点或加粗前缀包裹），按文件实际出现顺序列出除 `## Summary` 外的全部二级标题名称（例如：`章节路由：核心机制 · 裁决矩阵 · 适用边界 · Relations`，或使用指向页内真实二级标题的锚点链接），不得列出正文不存在的标题，也不替代 `## Summary` 的结论陈述。
- **渐进适用与日期纪律**：该契约仅对新建或因实质内容维护触达的超 `15 KB` 页面按需增补；不为对齐版式发起存量全库迁移，更不得因增补路由行刷新页面级 `verified_at`。定量指标的口径标注与缺失证据定级规则见 [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)。

## Writing style
- 先给结论：开头先写 Summary，第一屏就回答“这页在讲什么”
- 结构先于堆料：先分层，再展开；优先使用小节和列表
- 可扫描：段落短、标题清晰、30 秒内能抓到重点
- 面向复用：页面服务未来回答与维护，而不是只记录一次

## Wikilinks and relations
每个正式页面至少应包含 2 个 `[[wikilinks]]`。
链接应指向上位概念、相邻概念或被引用的方法页。不链接 `[[index]]` / `[[log]]` 来凑数：导航页不携带关系信息，完整目录由 `_meta/topic-index.md` 维护，`index.md` 保存任务入口。

`## Relations` 是可选结构；正文已有充分关联时，不为满足模板另加空区块。需要集中列出页面关系时，统一写在 `## Relations`，用 `SCHEMA.md` 允许的受控关系词表达语义；不再另设纯链接的 `## Related` 列表（`_meta/catalog.json` 只读取 Relations）：
- `refines`：细化某个上位页面
- `depends_on`：依赖某个前置规范或概念
- `conflicts_with`：与某页存在显式冲突或取舍
- `supersedes`：替代旧页面或旧结论
- `related`：存在明确的横向参考或语义关联，但不构成前置依赖或上下位细化

正文与关系说明中的正式页 `[[wikilinks]]` 应直接裸写，不用反引号包裹（字面语法示例除外），以保证人类阅读可点击且图谱检查（`via: body`）可识别。

关系值必须为 `[]` 或以逗号分隔的 `[[page-name]]` 列表，不附加自由文本说明；每个关系键在 `## Relations` 中最多出现一次（合并为单行逗号分隔列表），未使用的关系键直接省略而不保留空 `[]` 占位。`depends_on` 与 `refines` 仅指向正式知识页，原始材料统一写入 frontmatter `sources`。某条关系需要解释时，在正文或 `## Related` 中用带说明的条目写明，该链接同时列入 Relations（且 `## Relations` 置于补充说明的 `## Related` / `## Sources` 之前）；多外部文档引用页（如实体页）可在 `## Relations` / `## Related` 之后附编号 `## Sources` 列表供正文 `[1]` 脚注对照，但机器可读的权威 provenance 仍以 frontmatter `sources` 为准。关系区块用于检索和维护；证据仍写入 `sources`，不要把推断关系伪装成来源。

避免：孤立页面没有关联；链接堆砌但没有语义关系；为旧页面批量补关系导致大规模无意义 diff。

## Directory-specific rules
### `concepts/`
适合：架构、方法论、原理说明、边界规范

写法重点：先定义，再拆结构，再给规则。

### `entities/`
适合：产品、项目、组织、模型、人物

写法重点：它是什么、关键事实、与其他实体/概念的关系。

### `comparisons/`
适合：横向比较、方案对比、决策分析

写法重点：比较对象、比较维度、结论与取舍。

### `operations/`
适合：人类与 Agent 共用的操作指南、runbook 和维护契约。

写法重点：说明前提、权限、步骤、预期结果与失败处理；Wiki 中的命令示例不构成执行授权。

### `queries/`
适合：值得长期保存的问题与答案

写法重点：问题本身、结构化回答、为什么值得保存。

## What NOT to write
以下内容不应直接成为正式 wiki 页面：
- 原样复制聊天记录
- 没有整理的 raw 资料
- 一次性临时状态
- 没有长期价值的碎片信息
- 只有命令没有上下文的执行日志

## Update rules
更新页面时遵循：
- 保留原主题，不要越改越漂移
- `updated` 日期必须刷新
- 新增信息优先并入现有结构
- 只有页面混合多个职责或检索成本明显上升时才考虑拆页，不按行数机械拆分
- 主题已经分叉时建立新页面并互链

## Quality checklist
落库前至少检查：
- 文件名规范
- frontmatter 完整（含 `description`，`aliases` 无自别名或标签冲突）
- tags 来自 `SCHEMA.md`
- 页面有 Summary
- 至少有 2 个有效的裸写 `[[wikilinks]]`（正式页链接未用反引号包裹）
- `## Relations`（如有）单键单行、无空 `[]` 占位、`depends_on` / `refines` 不含 `raw/`
- 新建或大修后超 `15 KB` 的正式页已在前 `60` 行 `## Summary` 末尾补齐与正文一致的二级标题章节路由行
- 已同步 `_meta/topic-index.md`、`log.md` 与 `_meta/catalog.json`，任务入口变化时同步 `index.md`
- 页面可在 30 秒内扫描理解
- 内容确实有长期复用价值

## Anti-patterns
- 把 wiki 写成日记
- 把 wiki 写成 raw 仓库镜像
- 只写标题，不写摘要
- 缺少有用的正文链接或 Relations，形成知识孤岛
- 一个页面塞成超长杂烩
- 用临时会话结论直接覆盖长期知识

## Minimal template
最小模板只需保留：frontmatter、`# 标题`、`## Summary`、主体内容与有用的关联链接；需要集中列出关系时再保留 `## Relations`。

## Source and freshness guidance

对于重要结论，优先在同段或相邻句放具体 Wiki、raw 或官方来源；数字、当前外部行为、规范性规则、争议结论和多来源综合结论尤其如此。普通背景段落保留页面级 `sources` 即可。

来源事实与本地推导分开；本地推导使用 `[推论]`。凡外部变化可能导致 Agent 错误行动的知识均可设置 `review_by`；纯方法论不为年龄加日期。

页面局部复核只说明相关段落，不代表整页已复核；`updated` 仅表示文件最近编辑时间。无法确认时保留限制，不把未确认内容写成当前规则。

低风险、来源清楚且已有 Wiki owner 的外部知识，可以直接按最小改动沉淀到现有正式页面或入库规则；不因缺少 active workflow 证据而另建验证项目、试点门槛或新基础设施。涉及 Schema、active skill、runtime、cron、MCP、memory 或批量迁移时，另行走对应治理流程。

## Optional freshness and local claims

`volatility`、`verified_at`、`review_by` 与局部 `[!volatile]` block 的格式、日期边界和校验级别见 `SCHEMA.md`。写作上只需记住：
- 只有实际核验后才填写 `verified_at` 或 volatile block，模板不预填日期；局部核验紧邻具体断言，并标明版本/环境范围
- block 使用的新来源同步加入页面级 `sources`；局部通过不代表整页已复核
- `_As of: 日期 · Source: 来源_` 只是核对线索，不能替代 `verified_at` + `review_by`

## Relationship to other rules
这页定义“怎么写页面”，不是“信息该放哪里”。
- 内容归类边界见 [AI Agent Memory Skills Wiki Boundaries](/concepts/hermes-memory-skills-wiki-boundaries)
- 检索与回答顺序见 [AI Agent Retrieval Priority and Answer Path](/concepts/hermes-retrieval-priority-and-answer-path)
- 入库流程见 [Wiki Ingestion Workflow](/concepts/wiki-ingestion-workflow)
- 整体架构见 [Human and AI Agent Shared Knowledge Architecture](/concepts/hermes-knowledge-architecture)
- 健康检查规范见 [Wiki Lint and Health Check Standards](/concepts/hermes-wiki-lint-and-health-check-standards)

## Relations

- refines: [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)
- depends_on: [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)
- related: [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [hermes-wiki-lint-and-health-check-standards](/concepts/hermes-wiki-lint-and-health-check-standards), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki)

