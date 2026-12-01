---
title: Wiki Ingestion Workflow
created: 2026-04-16
updated: 2026-12-01
type: concept
tags:
  - knowledge-base
  - workflow
  - research
  - automation
sources:
  - repository:SCHEMA.md
  - concepts/hermes-wiki-page-writing-standards.md
  - raw/articles/towardsdatascience-persistent-knowledge-layer-2026-08-16.md
  - raw/articles/anthropic-components-of-agent-memory-2026-11-07.md
  - comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/prompts/organizer_system.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/prompts/analyzer_system.md
  - docs:https://www.cs.cornell.edu/~shmat/courses/cs6434/fellegi-sunter.pdf
  - docs:https://www.cambridge.org/core/journals/journal-of-symbolic-logic/article/on-the-logic-of-theory-change-partial-meet-contraction-and-revision-functions/7ED837BAD5FB6D9A7C77906D73527F9C
  - docs:https://www.semanticscholar.org/paper/Propositional-Knowledge-Base-Revision-and-Minimal-Katsuno-Mendelzon/779753587493e4574e29994a0c605bd467ae6732
status: stable
description: 定义外部材料入库流程：审查公开边界与再发布依据，按五类变更、缺失定级、非同口径指标隔离及人类决策优先于模型推论规则编译正式页面并验证。
aliases:
  - wiki-ingestion
  - knowledge-ingestion
  - Wiki外部材料入库流程
  - 公开准入审查与编译归档
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# Wiki Ingestion Workflow

## Summary
这页定义人类与受授权的 AI Agent 把外部材料编译进公开 wiki 的共享入库路径：先判断是否适合公开并核对再发布依据，再按许可保存 raw 或仅保留来源链接，按五类变更（`NEW / CONFIRM / UPDATE / CONFLICT / SUPERSEDE`）与四项反失真边界（单源未披露 vs 跨源确认缺失、非同口径定量指标隔离、人类正式决策优先于模型推论、关键限定词有界保留）更新正式页面，并同步主题目录、受影响的任务入口与 [log.md](https://github.com/on195594/wiki/blob/main/log.md)。

章节路由：`Goal` · `Standard flow` · `来源变化、候选发现与实体消歧（Fellegi–Sunter 记录链接模型）` · `五种分类与最小补丁（AGM 信念修正与次协调冲突保留）` · `抽取与合并的四项反失真边界（缺失定级、口径隔离与证据层级）` · `Filing rules` · `Quality bar` · `Anti-patterns` · `Review trigger` · `Relations`

## Goal
把适合公开的链接、文档、视频摘要等外部信息，稳定转化为可跨用户复用的长期知识。

## Standard flow
1. 先过公开边界
   - 不接收私密对话、本机状态、真实持仓、家庭资料、凭证、私有配置或个人任务台账
   - 公共知识必须脱离作者环境仍可理解；本机路径和私有会话不能充当公众可复验证据
   - 边界适用于 `raw/`、正式页、附件、`_meta/`、脚本和日志，不允许“先存 raw 再判断”
2. 按 [Schema 的再发布规则](/schema#conventions) 审查拟留存内容
   - 有明确依据且符合条件时，将来源链接、许可或授权依据、归档范围与所需署名一并记录；网页、论文、会议或音视频分别归入 `raw/articles/`、`raw/papers/`、`raw/transcripts/`。
   - 依据不明时，不归档全文、长摘录、译文或配图；正式页用 `docs:<URL>` 记录来源，保留书目信息和自行撰写的摘要。
3. 提炼主题、实体、概念、可复用结论
4. 搜索现有正式页，区分精确依赖和启发式候选，按下表逐 claim 输出分类与匹配依据
5. 按 NEW/CONFIRM/UPDATE/CONFLICT/SUPERSEDE 做最小补丁：
   - `entities/`
   - `concepts/`
   - `comparisons/`
   - `queries/`
   - `operations/`（可复用操作指南或维护契约）
   - 重要结论、数字、当前外部行为和规范性规则尽量在同段或相邻句放具体来源（多来源综合页应在对应段落显式链接具体 `[[raw-...]]` 或 `docs:` 来源，避免只在 frontmatter `sources` 汇总导致取证退化，见 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)）；本地推导使用 `[推论]`
   - 外部变化可能导致错误行动的知识按需添加 volatility/review_by，真实核验才填写 verified_at
   - NEW / CONFIRM / UPDATE 中若局部 `[!volatile]` claim 写入 `> source: X`，必须同时满足 `X ∈ page.frontmatter.sources`，否则该次 ingest 不算闭环；已有来源不重复添加，也不因此刷新整页 `verified_at`
   - 定量指标保留口径与期间（非同口径不折算合并），证据缺口区分单源未披露与跨源确认缺失；若触达后页面超 `15 KB`，按 [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards) 在 `## Summary` 末尾维护二级标题章节路由行
6. 为页面补充正文 `[[wikilinks]]`（正式页链接不用反引号包裹）与按需 `## Relations`（同类关系键合并为单行逗号分隔列表、省略空 `[]` 占位、`depends_on` / `refines` 仅指向正式知识页）
7. 更新 `_meta/topic-index.md` 的条目与 `Indexed pages` 计数，任务入口变化时再同步 [index.md](/)（使用标准相对 Markdown 链接；`status: draft` 标注草稿，已关闭的历史 plan/audit 不必进入主索引）
8. 在 [log.md](https://github.com/on195594/wiki/blob/main/log.md) 顶部按日期倒序记录公共仓库的 durable delta、证据边界和验证结果
9. 按 `wiki-health-check-runbook` 的 Safe metadata synchronization 执行同步与检查；先审查 raw 新增/删除，不能用同步清单掩盖误删。

## 来源变化、候选发现与实体消歧（Fellegi–Sunter 记录链接模型）

摄取新材料时，最大的结构性风险是在未加载现有知识库目录的情况下盲目新建页面——[towardsdatascience-persistent-knowledge-layer-2026-08-16](https://github.com/on195594/wiki/blob/547d52cc28f0d0fb9aea83b35f73ea208a2faec3/raw/articles/towardsdatascience-persistent-knowledge-layer-2026-08-16.md) 的实测表明，若抽取模型看不见现有 Wiki 概念与 `aliases`，仅靠字面名称处理 21 份文档就会产生 `149` 个概念节点（相比 19 个规范概念出现 `~7.8x` 碎片化膨胀）。

可借 Ivan P. Fellegi 与 Alan B. Sunter（1969，*Journal of the American Statistical Association* 64(328): 1183–1210，[*A Theory for Record Linkage* PDF](https://www.cs.cornell.edu/~shmat/courses/cs6434/fellegi-sunter.pdf)）提出的**三区段概率记录链接准则（Three-Zone Record Linkage）**理解“匹配 / 待复核 / 非匹配”的区别。其理论使用似然比 $W(\gamma) = \log_2 \frac{P(\gamma \mid \text{Match})}{P(\gamma \mid \text{Unmatched})}$ 与阈值划区；**本仓库没有估计这些概率或校准阈值**，下面只是 `[推论]` 确定性依赖发现与启发式候选复核，不能把名称命中直接宣称为高概率实体匹配：
1. **精确依赖与名称命中发现**：已被引用来源需重审时，在仓库根运行 `python3 _meta/scripts/wiki_reverse_lookup.py --root "$WIKI_ROOT" --source <精确来源字符串>` 列出全部直接依赖正式页；或新概念精确命中现有页面的 `slug / title / aliases`，先定位为候选 owner，再核对实体身份、claim、范围与时间；同名或别名命中不自动授权合并。只有精确 `sources` 边证明直接来源依赖。`WIKI_ROOT` 是调用者选择的仓库根；raw 快照不可覆盖，新快照保留新路径，旧来源路径只用于反查依赖。
2. **启发式候选与人工/Agent 语义复核（`heuristic candidate`）**：新来源尚未被引用时，精确反查可以返回 `[]`；继续按产品/实体/aliases/窄主题词搜索正式页 title、aliases、正文，并对受影响页运行 `python3 _meta/scripts/wiki_reverse_lookup.py --root "$WIKI_ROOT" --page <页面相对路径>` 读取关系出入边，结合正文中声明的适用范围（Scope）与生效时间裁决并入现有页还是拆分子页。记录每页命中字段、具体词、对应 claim 和需复查原因；反查失败必须报告，不当成没有依赖。
3. **不相关候选排除**：仅有 `agent`、`AI`、`workflow` 等高频宽泛词重合的干扰页明确排除并解释；候选不是确定性依赖，更不等于失效。

每次输出：`来源 | exact dependent/heuristic candidate | 页面 | 命中字段/词或精确 sources 边 | claim/范围 | 分类 | 修改/不修改理由`。无需新建永久 needs-review 字段或持久化索引。

## 五种分类与最小补丁（AGM 信念修正与次协调冲突保留）

`[推论]` 以下五类是本地编辑分类，可借 Carlos E. Alchourrón、Peter Gärdenfors 与 David Makinson（1985，*Journal of Symbolic Logic* 50(2): 510–530，[*On the Logic of Theory Change*，Cambridge Core 摘要](https://www.cambridge.org/core/journals/journal-of-symbolic-logic/article/on-the-logic-of-theory-change-partial-meet-contraction-and-revision-functions/7ED837BAD5FB6D9A7C77906D73527F9C)）及 Hirofumi Katsuno & Alberto O. Mendelzon（1991，*Artificial Intelligence* 52(3): 263–294，[*Propositional Knowledge Base Revision and Minimal Change*](https://www.semanticscholar.org/paper/Propositional-Knowledge-Base-Revision-and-Minimal-Katsuno-Mendelzon/779753587493e4574e29994a0c605bd467ae6732)，两篇原刊全文受付费墙限制，按公开摘要核对）的 revision/update 区分理解，但不实现这些逻辑算子。经典 AGM 在其前提下要求修正结果接纳新命题，并在新命题一致时保持一致性；Levi 恒等式 $K * P = (K \div \neg P) + P$ 本身不决定应删除哪条来源记录。本 Wiki 不是演绎闭合的信念集，保留冲突记录也不等于实现了次协调逻辑推理。**当两个同样处于有效期内的权威来源发生真实矛盾（`CONFLICT`）时，系统必须拒绝自动消解（Fail-Closed）**，绝不靠“新文档优先”静默覆盖旧结论：

| 分类 | 概念类比（非形式算子） | 判据 | 最小补丁操作 |
|---|---|---|---|
| **NEW** | 增添候选知识 | 无对应旧 claim，且核对后未发现同范围冲突 | 按页面阈值并入现有 owner 或新建正式页 |
| **CONFIRM** | 既有 claim 的证据增强；不只是逻辑蕴涵 | 新证据独立复现并确认既有 claim | 无需正文语义 diff；追加来源证据，只刷新真正复核范围的日期，局部核验不升级整页 |
| **UPDATE** | 限定范围的结论更新；不等同于 KM update | 旧知识在原范围成立，新证据反映局部演进或新增子范围（如 `Zone H3` 特例） | 只修改受影响段落并显式标注各自适用范围与时间窗 $[t_{\text{eff}}, t_{\text{sup}})$ |
| **CONFLICT** | 保留双方来源记录并暂停确定性采纳 | 新旧证据在同一适用范围与时点无法统一 | **禁止自动选边**：保留双方原话、来源、生效日期及证据主体层级（正式决策 vs 模型推论）；影响当前事实时在正式页 `## Relations` 建立 `conflicts_with`，触发检索门禁降级（[hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)） |
| **SUPERSEDE** | 按替代证据更新当前结论，历史记录保留 | 权威新规则/新版本明确废止同范围旧结论 | 新页/当前页建立 `supersedes` 指向旧页，正文说明生效范围与替代依据，旧页保留历史可回溯性 |

若旧页只说明主题而没有对应旧 claim，新断言归 NEW（可并入现有 owner）；不能仅凭 sources 中的版本名推断正文发生 UPDATE 或 SUPERSEDE。

不能为凑分类制造变更：同一来源可确认一个 claim、更新另一个；每项分别解释。只有实际验证后才填 `verified_at`；不能仅凭材料进入 raw 就把候选页视为当前已验证。

## 抽取与合并的四项反失真边界（缺失定级、口径隔离与证据层级）

参照 [anthropic-components-of-agent-memory-2026-11-07](https://github.com/on195594/wiki/blob/547d52cc28f0d0fb9aea83b35f73ea208a2faec3/raw/articles/anthropic-components-of-agent-memory-2026-11-07.md)、[managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki) 与 Anthropic [`knowledge-wiki` 抽取、消解及整理规程](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb)（[`analyzer_system.md`](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/prompts/analyzer_system.md)、[`organizer_system.md`](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/prompts/organizer_system.md)），编译正式页时须执行以下四条反失真约束：

1. **局部未见与跨源确认缺失双态分离（Local Absence vs. Confirmed Gap）**：将“缺失”视为待证假设。单篇材料未提及某事实、条款或风险时，仅可记为**“该来源未披露”**，严禁外推为全局不存在结论；只有交叉核查相关正式页、`raw/` 与当前可用权威源后仍无法闭合关键缺口，才在正文适用边界处标为**跨源确认缺失**，并明确点名闭合该缺口所需补充的一手材料类型（如完整会计附注、协议修订原件或原始评测归档），不在公共工作树铺设按源拆分的临时问题清单文件。
2. **非同口径定量指标隔离（Non-Comparable Basis Isolation）**：当多个来源给出同名但计算口径、样本分母或统计准则不同的数值（例如财报法定会计口径 vs. 信贷协议/卖方非标调整口径，或不同过滤子集上的评测得分，见 [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis)、[cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization) 与 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary)），必须各自附带 `口径定义/分母 | 期间 | 来源` 并列记录且声明不可直接比较；**口径差异不属于同范围真值冲突，严禁取均值、折算拼接或按 `CONFLICT` 强行择一覆盖**。
3. **人类正式决策优先于模型观察与空集推论（Human Decision Over Agent Inference）**：处理潜在矛盾或修订候选时必须区分证据主体层级——**严禁凭单次运行中 Agent 的顺带观察、置信度不足的摘要，尤其是“因某次检索未命中而做出的不存在/已淘汰推论”，去覆盖项目维护者、官方规范或权威公告记录在案的正式决策**；在 `CONFLICT` 并列记录中须显式区分哪一侧为正式决策记录、哪一侧为模型观测或本地 `[推论]`，且不得把单次任务的提示措辞当作长期项目规则写入标题或正文。
4. **关键定义与修订条款的有界逐字保留（Bounded Verbatim for Operative Clauses）**：凡涉及改变行动边界的规范性定义、触发阈值、豁免除外项及版本修订条款，在满足 [Schema 再发布许可条件](/schema#conventions) 前提下应保留关键限定原词并注明修订前后差异，不在入库阶段将复杂条件交互简化为笼统净效应摘要。

## Filing rules
- 值得长期复用的问答，归档到 `queries/`
- 横向分析放到 `comparisons/`
- 方法论与架构放到 `concepts/`（涉及具体工具时仅沉淀可迁移工作流模式，不镜像高频变动的 CLI/API 参数表）
- `entities/` 保留给确需跨源综合且公网无法直接检索替代的实体对象；纯公网可直接查核的产品、框架或官方文档不在库内重复新建或维护实体镜像（见 `SCHEMA.md` 与 [主题目录](https://github.com/on195594/wiki/blob/main/_meta/topic-index.md#entities)）

## Quality bar
满足以下至少一项才进入正式知识层：
- 以后高概率会再次用到
- 需要跨来源综合才能得到
- 对系统设计、配置、决策有长期价值
- 人类重新整理的成本较高

## Anti-patterns
- 把整段聊天直接复制进 wiki
- 把私密材料先写入 raw，再用“尚未提炼”解释公开边界缺失
- 把本机路径、私有 session 或未公开项目写成公众可复验来源
- 把合成示例描述成已经部署或获得授权的配置
- 没有来源就写死结论
- 只堆 raw，不更新正式页面
- 新建页面后不更新主题目录与 [log.md](https://github.com/on195594/wiki/blob/main/log.md)
- 普通低风险摄取也默认生成独立 AI review、exit/stderr 和前后 hash sidecar

## Review trigger

独立 AI 审查不是普通摄取的默认步骤。只在 Schema/治理规则变更、跨层推广、高风险事实、多来源冲突或确定性检查不足时触发；其他情况由现有 health check、Git diff 和父级事实核验收口。

## Relations

- refines: [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)
- depends_on: [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards)
- related: [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis), [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization)

