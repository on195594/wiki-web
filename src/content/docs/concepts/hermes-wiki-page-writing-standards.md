---
title: Wiki Page Writing Standards
created: 2026-04-16
updated: 2026-12-31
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
  - https://www.anthropic.com/research/components-of-agent-memory
  - comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb
status: stable
source_policy: normative
description: 定义 AI Agent wiki 正式页面的命名、frontmatter、结构（含超 15 KB 长页的 Summary
  与章节路由）、wikilinks、Relations 和质量检查规则。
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
- `type` 与所在目录职责一致；`status` 只表达生命周期，日期写进 `updated`、`review_by` 或正文（由 `_meta/scripts/wiki_health_check.py` 校验）
- 修改日期时只编辑页面首个 frontmatter，不替换正文或代码块中的示例日期
- `description` 一句话说明页面用途，帮助 Agent 路由，不能替代 `## Summary`；`aliases` 只放少量高价值同义词，不得重复页面自身文件名（slug）或与 `SCHEMA.md` 已登记标签冲突（由 `_meta/scripts/wiki_alias_audit.py` 审计）

## Recommended structure
推荐默认结构：
1. `## Summary`
2. 主体内容（按层次分节）
3. `## Practical checklist` 或 `## Decision rules`（如适用）
4. `## Anti-patterns`（如适用）
5. `## Relations`（需要集中表达页面关系时）

最少也要有：摘要、主体结构、关联链接。

### 超 15 KB 长页的首屏与章节路由

新建或实质大修后超过 `15 KB` 的正式页，应让读者读完开头就能判断：这页是否回答当前问题、在什么前提下成立、该跳到哪一节。参见 [Anthropic 对记忆组织方式的实验](https://www.anthropic.com/research/components-of-agent-memory)与 [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki) 中的工程取舍。
- `## Summary` 紧跟标题，先写当前有效结论与关键阈值，再写适用前提与边界（含未决 `CONFLICT` 或局部时效限制），必要时给上下游入口；推导、文献细目与样本分母留在正文。
- 首屏的章节路由由 `wiki-health-check-runbook` 中的同步命令生成。脚本按正文顺序读取除 Summary 外的二级标题，忽略代码示例和 HTML 注释。已有路由中人工选入且仍存在的下级标题也会保留。只在需要突出某个小节时手工增补其标题。
- 多行 `sources` 保持 YAML 块序列，不为缩短开头而合并成长行或删减来源。
- 超过 15,360 个 UTF-8 字节且有 Summary 与后续二级标题时补入路由。已有路由的短页也随标题同步。遇到多条路由或格式不明的说明文字时保留原文，按检查提示人工复核。路由更新不刷新 `verified_at`。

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

`## Relations` 格式由健康检查校验，细则见 `SCHEMA.md`：
- 每个关系键最多一行，值为逗号分隔的 `[[page-name]]` 列表，不附自由文本；未使用的键直接省略，不留空 `[]`。
- 所有关系键都只指向正式知识页。维护手册放在相关正文，原始材料列入 frontmatter `sources`。
- 关系需要解释时，写在正文或带说明的 `## Related` 条目中（置于 `## Relations` 之后），该链接同时列入 Relations；不另设纯链接的 `## Related`。
- 多来源页优先在关键断言旁写明来源名、对应版本或章节并链接原文。旧页已有的编号按原文对照，不用 `sources` 的排列顺序猜测编号。仅供跳转的关系不要当作独立证据。

避免：孤立页面没有关联；链接堆砌但没有语义关系；为旧页面批量补关系导致大规模无意义 diff。

## Directory-specific rules
### `concepts/`
适合：架构、方法论、原理说明、边界规范

写法重点：先定义，再拆结构，再给规则。

### `entities/`
适合：确需跨源综合且公网无法直接检索替代的实体对象（纯公网可直接查核的产品、框架或官方文档直接查上游源，不在库内重复维护镜像）。

写法重点：若经准入确需建立，聚焦跨源关键事实、适用边界及与其他概念的关系，不抄录易变命令手册。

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
- frontmatter 含 [Schema 必填字段](/schema#frontmatter)；若填写 `description`，用一句话说明页面用途；若填写 `aliases`，检查自别名与标签冲突
- tags 来自 `SCHEMA.md`
- 页面有 Summary
- 至少有 2 个有效的裸写 `[[wikilinks]]`（正式页链接未用反引号包裹）
- `## Relations`（如有）单键单行、无空 `[]` 占位、`depends_on` / `refines` 不含 `raw/`
- 新建或大修后超 `15 KB` 的正式页：Summary 先给结论与边界，末尾 `章节路由：` 与正文二级标题一致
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

来源事实与本地推导分开；本地推导使用 `[推论]`。凡外部变化可能导致 Agent 错误行动的知识均可设置 `review_by`（含为低波动主卡中的近期准则或接口切换增设局部 `[!volatile]` 窗口）；纯原典方法论不强制仅为页面年龄补加日期，已设年审排期的低波动页保持既有窗口而不无故删除。

页面局部复核只说明相关段落，不代表整页已复核；`updated` 仅表示文件最近编辑时间。无法确认时保留限制，不把未确认内容写成当前规则。

低风险、来源清楚且已有 Wiki owner 的外部知识，可以直接按最小改动沉淀到现有正式页面或入库规则；不因缺少 active workflow 证据而另建验证项目、试点门槛或新基础设施。涉及 Schema、active skill、runtime、cron、MCP、memory 或批量迁移时，另行走对应治理流程。

## Optional freshness and local claims

`volatility`、`verified_at`、`review_by` 与局部 `[!volatile]` block 的格式、日期边界和校验级别见 `SCHEMA.md`。写作上只需记住：
- 只有实际核验后才填写 `verified_at` 或 volatile block，模板不预填日期；局部核验紧邻具体断言，并标明版本/环境范围
- 每个 block 的 `source` 须与页面级 `sources` 中的一项逐字相同。两项结论依赖不同材料时，各自就近引源。只有分别完成核验且知道复核期限，才分块记录。不要让一个来源或日期覆盖另一项结论。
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

