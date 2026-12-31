---
title: Wiki Lint and Health Check Standards
created: 2026-04-16
updated: 2026-12-31
type: concept
tags:
  - agent
  - knowledge-base
  - workflow
  - configuration
  - debugging
sources:
  - repository:SCHEMA.md
  - repository:_meta/wiki-health-check-runbook.md
  - repository:_meta/scripts/wiki_maintain.py
  - repository:_meta/scripts/wiki_health_check.py
  - repository:_meta/scripts/wiki_markdown.py
  - repository:_meta/scripts/wiki_raw_hashes.py
  - repository:_meta/scripts/wiki_tag_audit.py
  - repository:_meta/scripts/wiki_alias_audit.py
  - repository:_meta/scripts/wiki_status_projection.py
  - repository:_meta/scripts/wiki_catalog.py
  - repository:_meta/scripts/wiki_public_content_check.py
  - comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki.md
  - concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/utilities.py
  - https://www.cs.utexas.edu/~lorenzo/corsi/cs380d/papers/p172-terry.pdf
status: stable
source_policy: normative
description: 定义 AI Agent wiki
  健康检查的方法与判据：自动门禁与只读顾问投影分工、正式页别名唯一性与逗号切裂校验准则、零构建耦合状态折叠与集中到期洪峰预警，以及严重性原则和通过标准。
aliases:
  - wiki-health-check
  - wiki-lint-standards
  - agent-wiki-lint-and-health-check-standards
  - Wiki健康检查与Lint规范
  - 知识库自动门禁与人工审查标准
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# Wiki Lint and Health Check Standards

## Summary
AI Agent wiki 的健康检查不是“看看文件还在不在”，而是持续验证知识库是否仍然可检索、可维护、可导航、可扩展，尽早发现知识孤岛、结构漂移、标签与别名失控、索引失真、集中到期洪峰和陈旧或冲突内容。

本页只定义方法与判据。具体已启用检查码、严重性映射、命令和退出码以 `_meta/scripts/` 下的脚本为准，操作步骤见 `wiki-health-check-runbook`；字段与枚举规则见 `SCHEMA.md`。本页不复述具体脚本检查码清单，避免脚本更新后文档失步。

## Canonical goal
一次合格的健康检查至少要回答：
- 页面之间还能不能连起来，索引还能不能正确导航
- 页面结构、frontmatter 和标签是否仍受 `SCHEMA.md` 约束
- 原始快照是否被改动，机器可读清单是否与页面同步
- 是否有越过公开边界的内容
- 哪些页面已经陈旧、过大或相互矛盾

## Scope
检查覆盖 `index.md`、其链接的 `_meta/topic-index.md`、`log.md`、`SCHEMA.md` 和全部正式页目录。`raw/` 不套用正式页写作模板，但仍受链接、公开边界和原始快照 hash 检查约束。结构通过不代表事实正确或对两类读者都易用。

## Automated vs human checks

| 类别 | 由谁判断 | 说明 |
|---|---|---|
| 断链、索引覆盖、语义入链、frontmatter 与枚举、标签登记、Relations 语法、raw hash、catalog 同步、日期字段格式与到期、近重复页、公开边界、正式页别名唯一性与疑似逗号切裂碎片 | 确定性脚本（`wiki_maintain.py --check`） | P1 阻断，P2 可见但不阻断；公开边界区分阻断性 `violations` 与非阻断 `candidates`（见 `wiki-health-check-runbook`）；新增检查须保持确定性、只读、零外部依赖与可离线属性 |
| 临期窗口分诊；集中到期洪峰、冲突边对称性、关闭页承接和正文缺口候选 | 只读顾问报告（`--freshness`、`--status-view`） | 报告发现不阻断；`--status-view` 显式接收基准日并仅输出到标准输出 |
| 外链存活 | 网络检查（lychee，周期运行） | 与确定性门禁分开，结果随网络变化 |
| 事实陈旧、跨页实质矛盾、页面是否混合多个职责、description 是否具体、两类读者是否能用 | 人工或审查 Agent | 脚本 PASS 不覆盖这些；结论须回到原文核实 |

页面长度只作人工分诊信号，不设机械行数阈值；只有页面混合多个职责、检索成本明显上升时才拆分。语义冲突和当前适用性由检索 Agent 按 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 判断，不设固定 stale 天数。

## Severity principles
- **P0**：核心文件或索引缺失、wikilink 断裂、行前缀污染，导航本身已不可信
- **P1**：门禁失败，规则与内容已经错配（如未登记标签、raw 快照漂移、非法日期字段）
- **P2**：维护提醒，不阻断无关修改（如到期复核、近重复候选、只有索引入链的页面）

共享解析规则由 `wiki_markdown.py` 维护。重复元数据键或无法解释的关系行会阻断检查。可合并的重复关系键只提醒维护者整理。原文指纹的日常同步和例外处理共用一个写入入口，操作步骤见 `wiki-health-check-runbook`。

每条检查码属于哪一级以脚本为准；调整级别时同步改脚本、测试和 runbook，而不是只改本页。

## 路由别名（aliases）唯一性与切裂校验准则

参照 `SCHEMA.md` 别名约定、[managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki) 与 [Anthropic `knowledge-wiki/utilities.py` 的 `wiki_lint()` 实证](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/utilities.py)（无同步门禁蒸馏下易残留跨页重名别名与法人后缀切裂碎片），正式页 `aliases` 的结构校验遵循四项判据（由 `wiki_alias_audit.py` 实现并接入 `--check`，逐条检查码与级别见 `wiki-health-check-runbook`）：

- **跨活跃正式页唯一性（P1）**：两个及以上非 `closed` 正式页声明经空白裁剪与大小写折叠后相同的别名，或别名与另一非 `closed` 正式页文件名词干相同时，会导致检索路由指向不明，须归口至唯一主维护页或改写为带领域限定的同义词；`status: closed` 历史页仅与声明 `supersedes` 承接它的现行页重名时豁免，两个 `closed` 页互撞或与未声明承接的现行页重名降为 P2 提醒。
- **自指词干、注册标签遮蔽与格式拦截（P1）**：禁止将页面自身文件名词干（`slug`）重复写入 `aliases`，禁止使用 `SCHEMA.md` 已注册 `tags` 充当别名遮蔽分类维度；纯 ASCII 英文别名须遵守 `lowercase-kebab-case`，空串、首尾空白、未加引号的布尔/空值/数字及非法行内列表同样阻断。
- **内嵌逗号切裂碎片检测（P2）**：未加引号的 YAML 行内列表（如 `[Acme, Inc.]` 或 `[Smith, 2026]`）会被解析器静默拆成孤立的法人后缀（`Inc.`、`Ltd.`、`LLC`、`Corp.`）或年份残片；检查器识别此类切裂残片，并提示纯 ASCII 名称改写为 `lowercase-kebab-case`（如 `acme-inc`，与上一条格式判据一致），含逗号的非纯 ASCII 名称加引号包裹或精炼为短别名。
- **单源短路防级联噪声**：同一别名条目若已命中“重复自身 `slug`”、“遮蔽已注册标签”或“内嵌逗号切裂残片”，同一轮扫描短路跳过后续跨页重名累计，避免单处笔误放大为多条告警。

## 零构建耦合状态投影与集中到期洪峰预警

持久 Git 知识库需要汇总活跃冲突、临期声明与跨源缺口供维护分诊，但若照搬一次性蒸馏流水线在工作树内生成受跟踪的静态问题队列或升级清单文件，会引发正文修改与汇总台账脱节的双写失步，以及剩余天数随自然日递减导致的每日无意义脏树。借鉴 [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy) 中 [Bayou 状态折叠投影思想](https://www.cs.utexas.edu/~lorenzo/corsi/cs380d/papers/p172-terry.pdf)，状态聚合须遵循**零构建耦合按需只读投影**原则：

1. **零受跟踪汇总产物与显式时钟注入**：`--status-view` 对工作树和外部注入的 UTC 基准日 `--as-of` 做只读投影（标准输出；完成报告即返回 `0`，参数或读取错误返回 `2`），不在仓库内落盘动态风险台账，确保离线单测可复现。
2. **冲突边对称性与关闭页承接审计**：将 `## Relations` 中的 `conflicts_with` 折叠为无向对，并将仅单侧声明的冲突边作为提醒列出（`SCHEMA.md` 不强制双向声明，检索端已按出入边双向处理，见 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)）；同时反查 `status: closed` 页面的入站 `supersedes`，区分“已有现行页承接”与“无替代历史封存快照”。
3. **双粒度临期扫描与集中到期洪峰预警（Review Cliff）**：同步扫描页面级 `review_by` 与局部 `[!volatile]` 块；当单一 `review_by` 日期绑定的正式页数量达到分诊阈值（例如同批核验导致数十篇页面集中在同一天到期）时，提前在宽窗口（如 90–120 天）输出集中到期洪峰预警，可按影响和主题提前安排实际复核。排期不改变 `review_by`，无法核实的条目保留原期限和缺口，处理方式见[复核指南](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md#freshness-ownership-and-disposition)。
4. **正文跨源缺口与口径分歧分层抽取**：在剥离代码块并排除元规范页规则定义句后，按需区分待执行评测规程（`NOT_RUN`）、页内来源算术或协议口径分歧、待补核一手材料（跨源确认缺失）与付费墙或样本范围限制。`[推论]` 新建或大修页面可按需使用行首 `[缺口: 跨源确认缺失]` 或 `[冲突: 口径分歧]` 前缀提升行级抽取精度，不强制存量页面回填迁移。

**规范与实现边界**：检查码、命令行参数和退出行为以 `_meta/scripts/` 与 `wiki-health-check-runbook` 为准。状态投影的正文命中和冲突边只供分诊，实际缺口或事实冲突须回到来源核实。

## Recommended workflow
1. 运行 `wiki_maintain.py --check`，按严重性处理 P0/P1
2. 对改动涉及的页面做人工语义审查：来源、矛盾、适用范围
3. 若允许修复，按优先级修复并重跑门禁
4. 有长期意义的结果写入 [log.md](https://github.com/on195594/wiki/blob/main/log.md)，不记录个人运行状态

频率：日常修改后跑确定性门禁；每周 CI 跑全量门禁、freshness 扫描和外链检查；大规模重构前后做完整检查并对比。

## Human and Agent usability review
在结构检查后抽查真实任务：人类能否从索引找到解释、操作与参考入口，第一屏能否理解范围和结论；Agent 能否凭标题/description 找到同一页、追到来源并识别权限和产品边界。此项是人工语义审查，现有脚本不自动证明通过。

## Pass criteria
- 确定性门禁无 P0/P1，公开内容阻断违规（`violations`）为 0，新增公开边界候选（`candidates`）已完成人工复核
- 没有长期只靠索引入链的孤立页
- 所有正式页进入[主题目录](/topics)，仅 `queries/` 中 `status: closed` 的历史计划可退出目录；`draft` 页保留并标注草稿。[index.md](/) 只维护任务入口，不承载完整清单和页数计数
- 到期复核提醒有人处理，而不是通过删除日期字段消除
- 日志持续可追踪

## Anti-patterns
- 只看文件存在或脚本 PASS 就算健康
- 规则写在文档里却没有执行器，或执行器改了文档没跟上
- 发现问题但长期不处理
- 每次都全量大修，缺少日常轻量维护
- 在工作树内维护受跟踪的动态过期或缺口汇总台账制造双写失步，或任由大批页面堆积在同一 `review_by` 日期形成复核洪峰

## Output format
一份 lint 报告至少包含：检查范围、问题统计、按严重性分组的问题与文件路径、建议动作、是否需要立即修复，以及哪些项目未被检查。

## Relationship to other rules
这页定义“怎么检查 wiki 是否健康”。页面怎么写见 [Wiki Page Writing Standards](/concepts/hermes-wiki-page-writing-standards)，内容怎么入库见 [Wiki Ingestion Workflow](/concepts/wiki-ingestion-workflow)，整体架构见 [Human and AI Agent Shared Knowledge Architecture](/concepts/hermes-knowledge-architecture)。

## Relations

- refines: [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards)
- depends_on: [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)
- related: [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [agent-shared-wiki-index](/operations/agent-shared-wiki-index), [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki), [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy)

