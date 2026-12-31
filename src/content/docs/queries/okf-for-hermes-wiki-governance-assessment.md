---
title: OKF Concepts for AI Agent Wiki Governance Assessment
created: 2026-06-18
updated: 2026-12-26
type: query
tags:
  - agent
  - knowledge-base
  - governance
  - context-engineering
sources:
  - raw/articles/google-cloud-okf-knowledge-catalog-2026-08-26.md
  - https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md
  - docs:https://github.com/open-knowledge-format/open-knowledge-format
  - docs:https://cloud.google.com/blog/products/data-analytics/introducing-okf-v0-3
  - docs:https://okf.md/spec/
  - docs:https://github.com/GoogleCloudPlatform/open-knowledge-format/blob/main/SPEC.md
  - docs:https://www.marktechpost.com/2026/06/16/google-cloud-introduces-open-knowledge-format-okf-a-vendor-neutral-markdown-spec-for-giving-ai-agents-curated-context/
  - repository:SCHEMA.md
  - repository:index.md
  - repository:log.md
  - repository:_meta/page-template.md
  - repository:_meta/scripts/wiki_reverse_lookup.py
  - raw/articles/laws-of-software-engineering/index.md
  - raw/papers/arxiv-2210-03629-react.md
  - repository:_meta/scripts/wiki_catalog.py
  - repository:_meta/scripts/wiki_maintain.py
  - concepts/hermes-memory-skills-wiki-boundaries.md
status: stable
description: 对照 OKF v0.3 原文说明本地 Wiki 的来源、核验、检索与整包交换边界，区分 Google Cloud 的 v0.2 实现案例。
aliases:
  - okf
  - open-knowledge-format
  - knowledge-object
  - llm-wiki
  - okf-for-agent-wiki-governance-assessment
  - OKF开放知识格式治理评估
  - 机器可读知识库增强边界
volatility: low
---

# OKF Concepts for AI Agent Wiki Governance Assessment

## Summary
本库借鉴 [OKF v0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md) 的做法，让读者从目录找到知识页，再核对来源、适用时间和替代关系。接入本库请走 [Agent 检索入口](/operations/agent-shared-wiki-index)，字段差异见 [SCHEMA 对照表](/schema#local-fields-vs-okf-v02--v03)。本地检查通过只说明检查所覆盖的结构，不能据此把仓库根目录当作原生 OKF 包交付。

## Decision
采纳“知识对象增强”而不是“迁移到 OKF”：

- AI Agent wiki 的 canonical 架构仍是 [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture) 定义的 raw / compiled wiki / schema 分层。
- OKF 只提供设计参考：Markdown 文件、YAML metadata、文件链接图谱、Agent 可消费上下文。
- 本地命名采用“知识对象增强”或“Agent-readable knowledge object convention”，不把 OKF 作为本地规范名。

## Adopt now

### Optional `description`
用于 Agent 路由和页面预览，适合新页面和高价值治理页。

边界：不能替代 `## Summary`，也不能作为事实来源。

### Conservative `aliases`
仅用于明显同义词和高频缩写，例如 `OKF` / `Open Knowledge Format`。

边界：不能替代 canonical 文件名、tag taxonomy 或 index 导航。

### `## Relations`
用于表达页面之间的语义关系：

```markdown
## Relations

- refines: [[hermes-knowledge-architecture]]
- depends_on: [[hermes-wiki-page-writing-standards]]
- related: [[agent-shared-wiki-index]]
```

边界：`Relations` 是推理/维护关系；证据仍写入 `sources`。

### Machine-readable `_meta/catalog.json`

本仓库已使用 `_meta/catalog.json` 汇总正式页的受支持 metadata 与显式 `Relations`，供 Agent 先筛选候选页，再按需读取正文。清单由 `_meta/scripts/wiki_catalog.py` 生成，保留 `okf-bundle-catalog` / `0.2` 这一历史本地格式标识；它不是 OKF 官方定义的 catalog 交换格式，也不表示符合全部 OKF v0.2 规范。对接方须按本地脚本契约读取，不能仅凭名称推定兼容。

同步清单前审查 raw 新增、删除及其授权，操作与验证步骤集中在 [Safe metadata synchronization](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md#safe-metadata-synchronization)。catalog 不收录 `sources` 或普通出链，不能替代页面来源、核验记录或完整知识图谱；具体字段以 `repository:_meta/scripts/wiki_catalog.py` 为准。

### Field mapping instead of look-alike fields

字段语义统一查 [SCHEMA 对照表](/schema#local-fields-vs-okf-v02--v03)。[规范 §5 与 §10](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md) 区分文档核验与单次运行证明。例如，核过公式定义，仍须另有执行回执和确定性检查才能证明某个数字由约定计算得出。本地结构门禁不提供这类证明。

### 直接读取仓库会遇到什么

按 [SPEC v0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md) 读同一份文件，有三处差异会直接改变检索结果或交换范围。

- **发现范围（§3–4、§11.1）**。`_meta/` 和 `raw/` 不以点开头。[页面模板](https://github.com/on195594/wiki/blob/main/_meta/page-template.md) 有 `type: concept`，通用扫描会把它当成知识页。历史快照也可能被收录，甚至不能解析，例如 [ReAct 摘录](https://github.com/on195594/wiki/blob/main/raw/papers/arxiv-2210-03629-react.md) 的未加引号标题含冒号加空格。本地按正式目录选页，原始快照保持不变。
- **保留文件（§3.1、§8–9）**。[根索引](/) 即使有 `type` 也不能算概念。[软件工程法则原始索引](https://github.com/on195594/wiki/blob/main/raw/articles/laws-of-software-engineering/index.md) 带有子目录索引不应有的 frontmatter，[本地日志](https://github.com/on195594/wiki/blob/main/log.md) 也采用每项操作一个标题的历史格式。仅添加版本号无法解决这些差异。
- **证据与现行页（§5–6、§11.2）**。原生读取会漏掉本地字符串来源和 wikilink 关系，按现行知识过滤还会排除 `status: active` 的 [Agent 入口](/operations/agent-shared-wiki-index)。本地查来源依赖与查旧页承接须分开，分别使用[反查工具](https://github.com/on195594/wiki/blob/main/_meta/scripts/wiki_reverse_lookup.py)的 `--source` 和 `--page`。页面更新时间不能证明后来增写的断言已获核验。

本库由 [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow) 指导写入，由 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 判断能否复用。具体产品、Agent Skill 或执行环境的行为需另查对应版本，不能从格式规范推出。

### Read-only validation first
先用[维护脚本](https://github.com/on195594/wiki/blob/main/_meta/scripts/wiki_maintain.py)的 `--check` 模式核对关系目标、别名冲突和清单同步，再抽查检索结果。看 `description` 能否把问题引到恰当的段落，沿该段落的来源回查原始记录，核对版本、时间、样本与结论。路径可解析和来源能反查，都不能证明材料支持该断言。新增约定先做只读评估，再决定是否纳入强制检查。

## 企业规模化实现证据：Google Cloud Knowledge Catalog

[Google Cloud 2026-08-26 文章](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/google-cloud-okf-knowledge-catalog-2026-08-26.md) 中的 `okf` Aspect 明确按 **OKF v0.2** 设计。以下内容限于该示例和当时的服务说明。例如，示例也把导航和日志发布为 Catalog Entry，这不改变 v0.3 对保留文件的判定。实际接入须另查目标版本的接口、限制和权限。

### 来源中的实现事实

- **对象映射**：EntryGroup 承载一个 bundle；`okf-bundle` EntryType 表示概念；`overview` Aspect 保存 Markdown 正文；`okf` Aspect 保存来源、验证、状态、失效时间、运行时与证明等 13 类结构化信号。
- **三级检索**：`searchEntries` 先找候选；`LookupContext` 每次最多读取 10 个条目并用 `context_budget` 限制格式化上下文；需要完整结构化信号时再调用 `entries.get(view=ALL)`。
- **权限分离**：读取 Agent 使用 `roles/dataplex.catalogViewer`；发布身份使用 `roles/dataplex.catalogEditor`；EntryGroup IAM 向条目继承。
- **生命周期**：`kcmd push` 是幂等 upsert，但每次重写全部条目；概念删除需要显式 `kcmd delete`，整个 bundle 可删除 EntryGroup，而共享 EntryType/AspectType 保留。
- **检索边界**：数组字段的子字段不能直接做服务端谓词过滤；时间谓词不能使用完整 RFC3339 时间戳；`LookupContext` 不会沿正文链接自动遍历，而且一次调用只解析同一 Region 的条目。

### 对 AI Agent 的边界化含义

- 这篇文章补充的是“当 bundle 数量、身份边界和跨项目发现成为真实问题时，Catalog 如何承载”的实现证据，不是本地接入 Google Cloud 的授权。
- `[推论]` 如果未来出现多个团队分别拥有知识包、Agent 需要跨项目搜索、不同读取身份必须看到不同条目，才值得把 Catalog 作为项目级候选，并先比较本地 Markdown 检索、权限和运维成本。
- `[推论]` 可复用的本地原则只有三点：候选搜索与正文/证明读取分层、读写身份分离、删除与退役显式化；这些原则继续由现有 Wiki/检索/生命周期 owner 承载，不创建新 Skill、MCP 或运行时服务。

## Scoped verification note

- **2026-11-06（v0.2 核对）**：Codex AI 审查 Agent（底层模型版本未记录，非人类复核）对照 [OKF SPEC v0.2](https://github.com/GoogleCloudPlatform/open-knowledge-format/blob/main/SPEC.md) 的 §4–5 与本仓库 `SCHEMA.md` 对照表、`wiki_catalog.py`，核对了字段兼容范围：本地 `sources` 是字符串列表，`verified_at` 只有日期，正文关系使用 wikilinks；这些不能直接当作 OKF 原生来源对象、核验身份与标准 Markdown 链接。
- **2026-11-25（v0.3 演进与全库一致性复核）**：AI 审查 Agent 在线核对 Google Cloud 官方发布说明 [Introducing OKF v0.3](https://cloud.google.com/blog/products/data-analytics/introducing-okf-v0-3)（2026-11-19）、[OKF 注释规范 v0.3](https://okf.md/spec/)（2026-11-18）及迁移后的独立组织仓库 [open-knowledge-format/open-knowledge-format](https://github.com/open-knowledge-format/open-knowledge-format)（确认旧仓 `GoogleCloudPlatform/open-knowledge-format` 已标为 deprecated），同步 `SCHEMA.md` 的 v0.2/v0.3 对照表并核验全库 138 篇正式页的 YAML 1.2 可解析性与 `_meta/catalog.json` 同步状态。

以上两次均为针对规范文本与本地治理脚本的范围化复核，不重验上文企业 Catalog 的产品接口、不作原生 OKF 全 bundle 合规认证，也不补写整页 `verified_at`。`closed` 表示完成或被替代的本地生命周期，导出时须读实际语义，不能统一映射为 `deprecated` 或自动填写 `superseded_by`。

## Defer or reject

### Defer `resource`
暂不默认新增 `resource` 字段。当前页面身份已经由相对路径承担，证据由 `sources` 承担。只有在 validator 和检索层证明具体价值后，再考虑兼容映射。

### Defer full `aliases` rollout
不批量补旧页面。只在新页面或高频页面使用。

### Reject full migration
不为格式统一而将现有页面一次性迁移到 OKF 风格；这会制造大量无意义 diff、审计噪声和回滚压力。

### Export only for an actual consumer

只有出现明确的外部消费者时才评估窄范围导出：转换 wikilinks、来源与日期字段，并按语义处理生命周期。`closed` 可能表示决策已完成，也可能表示结论被替代，不能一律映射为 OKF `deprecated`；具体对照仍由 [SCHEMA.md](/schema) 唯一维护。当前未实现导出器，不为潜在兼容需求修改整库正文。

### Reject default external graph/runtime dependencies
默认不引入图数据库、外部向量库或专有 catalog。Google Cloud 的实现说明证明了企业 Catalog 是可行的规模化选项，但没有证明当前 AI Agent 存在该规模问题；只有真实的跨团队发现、权限隔离或数据共置需求出现后，才按项目级方案另行比较和授权。同理，面向封闭语料的一次性云端批处理蒸馏流水线（对照见 [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki)）可提供首屏阅读经济学与二次原文回核参考，但不替代本地版本化门禁架构。

## Pilot scope and current rollout status

知识对象增强最早在 [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)、[wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)、[hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards)、[hermes-wiki-lint-and-health-check-standards](/concepts/hermes-wiki-lint-and-health-check-standards) 和 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 试点。当前清单与页数见[主题目录](/topics)，机器检索以[本地 catalog](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/_meta/catalog.json) 为入口。历史复核中的篇数只对应当时的快照。

后续维护继续遵循按需最小补丁原则：新建或触达页面时保持 YAML 1.2 兼容写法、简洁路由 `description` 与正式页关系边界，不为追求原生 OKF 字段外观而启动破坏性格式迁移。每次修改后同步 catalog、运行门禁并更新 [log.md](https://github.com/on195594/wiki/blob/main/log.md)；结构元数据齐备不代表页面事实已获全面核验。

## Governance risks

### Naming drift
不要并行使用 OKF、LLM-wiki、Knowledge Object、AI Agent object 多套名字。对外统一称为“知识对象增强”。

### Source vs inference mixing
`sources` 表示证据来源；`Relations` 表示页面关系。不能把推断关系当成事实来源。

### Active-layer bleed
该方案只属于 wiki/schema/validator 层。不得因此修改 memory、active skills、cron、MCP、runtime、wrapper 或 gateway。

### Migration pressure
不承诺自动补齐旧页。只有页面被真实任务触达，才增量补充可选 metadata。

## Relations

- refines: [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)
- depends_on: [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards), [hermes-wiki-lint-and-health-check-standards](/concepts/hermes-wiki-lint-and-health-check-standards), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)
- related: [agent-shared-wiki-index](/operations/agent-shared-wiki-index), [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [agent-context-engineering](/concepts/agent-context-engineering), [progressive-knowledge-system-growth](/concepts/progressive-knowledge-system-growth), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki)

