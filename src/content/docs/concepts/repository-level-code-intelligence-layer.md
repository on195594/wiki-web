---
title: Repository-Level Code Intelligence Layer
created: 2026-05-17
updated: 2026-12-26
type: concept
tags:
  - ai-coding
  - architecture
  - workflow
  - context-engineering
  - agent
  - project
sources:
  - raw/articles/marktechpost-repowise-repository-code-intelligence-2026-05-15.md
  - raw/articles/towardsdatascience-context-compiler-coding-agents-2026-08-01.md
  - https://arxiv.org/html/2407.01489v2
  - https://aider.chat/2023/10/22/repomap.html
  - https://aider.chat/docs/repomap.html
  - https://sourcegraph.com/blog/announcing-scip
  - https://arxiv.org/html/2404.05427v3
  - https://aclanthology.org/2025.acl-long.426.pdf
  - https://aclanthology.org/2025.findings-emnlp.430.pdf
  - https://arxiv.org/html/2602.11988v3
  - https://arxiv.org/html/2601.20404v2
  - https://thomas-zimmermann.com/publications/files/zimmermann-icse-2004.pdf
  - https://cursor.com/blog/semsearch
  - https://forum.cursor.com/t/what-do-you-think-about-cursor-removing-the-codebase-indexing-settings/165899
  - https://github.com/BurntSushi/ripgrep
  - https://www.sqlite.org/fts5.html
  - https://microsoft.github.io/language-server-protocol/
  - https://arxiv.org/html/2609.04898v2
status: stable
description: 区分词法匹配、AST、LSP 导航和 SCIP 索引，结合版本共变确定查阅范围，按样本与指标分别评估代码定位、修复和常驻上下文开销。
aliases:
  - repo-code-intelligence
  - 仓库级代码智能层
  - 语法AST与编译器语义索引图谱
volatility: medium
review_by: 2027-04-24
verified_at: 2026-12-07
---

# Repository-Level Code Intelligence Layer

## Summary

已知错误串或配置键时先查文本，需要结构时读语法树，遇到同名符号、重载或跨文件接口再查定义与引用。把目标代码、必要的接口、测试与仓库要求交给 Agent。**定位到正确文件、修好问题、减少成本需要分开验证。** 这些选择适用于代码定位、修改与审查，实际覆盖取决于语言工具和索引所对应的代码版本。

这页编译自 [marktechpost-repowise-repository-code-intelligence-2026-05-15](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/marktechpost-repowise-repository-code-intelligence-2026-05-15.md) 与 [towardsdatascience-context-compiler-coding-agents-2026-08-01](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/towardsdatascience-context-compiler-coding-agents-2026-08-01.md)，并补充 [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management)、[codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering) 和 [claude-code-practical-workflow-tips](/concepts/claude-code-practical-workflow-tips)：这些页面分别关注上下文预算、agent 工作流分层和 Claude Code 使用方式；本页关注代码仓库本身如何变成可分析、可验证的知识层。

章节路由：`Core principle` · `Task-scoped context compilation` · `代码定位与检索范式对照（实证边界）` · `Repository intelligence layers` · `[推论] 参数化代码智能与上下文治理裁决矩阵（R_loc / P_sym / H_ctx / C_co）` · `AI Agent mapping` · `Relationship to existing concepts` · `What to preserve, what not to preserve` · `Practical checklist` · `Limits` · `Relations`

## Core principle

不要让 coding agent 以“读整个仓库”作为理解项目的默认入口。

更稳的入口是：先把仓库变成结构化信号，再把高价值信号按任务范围交给 agent。仓库结构、符号引用、调用/继承图、共变历史、死代码候选和架构决策记录，应当先被分析、排序、筛选，再按需装配进任务上下文；而常驻的 `AGENTS.md` / `CLAUDE.md` 只应承载非标准约束与验收命令，不应用大段静态仓库概览挤占每次会话的推理预算。

## Task-scoped context compilation

[towardsdatascience-context-compiler-coding-agents-2026-08-01](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/towardsdatascience-context-compiler-coding-agents-2026-08-01.md) 补充了一个更窄的任务层原则：coding agent 的上下文应围绕当前目标编译，而不是把检索到的材料持续累加。

1. **目标驱动**：先确定要修改、审查或解释的文件、符号与行为，再选择上下文。
2. **分层装配**：目标代码、相关测试、错误与验收条件保留全文；可达依赖优先保留接口、类型、docstring 和关键约束；不可达且没有项目级约束作用的材料默认排除。
3. **扩展依赖定义**：AI Agent 的“依赖”不只包括 import/call graph，还包括 `AGENTS.md`、README、ADR、fixture、配置/schema、CLI/API 契约、当前 diff 和用户边界。
4. **显式不确定性**：动态派发、反射、插件注册、事件订阅、同名符号与配置驱动入口应标记为 unknown，并保留扩大读取范围的回退路径。
5. **选择可解释**：上下文包应说明为什么保留全文、为什么只保留接口、为什么排除其他材料，以及哪里可能遗漏。

这是一种任务上下文装配原则，不是对文章 Python 静态分析器的默认采用，也不能替代项目规则读取、根因调查或父级验证。

## 代码定位与检索范式对照（实证边界）

先看任务要求定位文件、找齐符号，还是提交能通过测试的补丁。下表各研究的任务筛选、模型和尝试次数不同，比较方案时应固定这些条件。

| 定位 / 检索范式 | 代表工作与机制 | 一手实验观测（特定基准） | 适用场景与边界 |
| :--- | :--- | :--- | :--- |
| **分层定位** | [Agentless 表 1](https://arxiv.org/html/2407.01489v2)从目录、类和函数签名定位到编辑行，再生成和筛选补丁 | GPT-4o 在 SWE-bench Lite 解决 96/300 题 | 32% 衡量整套修复流程，无法单独量化签名骨架的贡献 |
| **结构搜索与频谱故障定位（SBFL）** | [AutoCodeRover 表 2、§6.2](https://arxiv.org/html/2404.05427v3)结合类和方法搜索与测试执行差异 | SWE-bench Lite 中，常规 `@1` 解决 57/300 题，`ACR-sbfl` 解决 66/300 题 | 后者拿到开发者测试套件，除了提供可疑方法，还用测试验证补丁并允许重试。不能把差额全归因于定位 |
| **依赖图多跳定位** | [LocAgent §5.1、表 4 和表 8](https://aclanthology.org/2025.acl-long.426.pdf)沿导入、调用和继承边寻找目标 | 排除补丁未修改现有函数的题目后，保留 SWE-bench Lite 的 274/300 题。微调 Qwen2.5-32B 的**文件级 Acc@5 为 92.70%**，要求前 5 个候选文件覆盖补丁涉及的全部目标文件 | 同一行的函数级 Acc@10 为 77.01%。表 8 另用 Claude 3.5 编辑，微调 Qwen 定位的修复 Pass@10 为 36.13%。定位命中和修复成功不能互换 |
| **AST 分块** | [cAST §3.1–3.2、表 1](https://aclanthology.org/2025.findings-emnlp.430.pdf)递归切分过大的节点，合并相邻小节点 | 与固定大小分块相比，RepoEval 的 Recall@5 在三种检索器上提高 1.8 至 4.3 个百分点，最大增幅来自 GIST | SWE-bench Lite 是另一组补丁生成任务，不能把最大检索增幅套在每个模型的修复率上 |
| **文本匹配与语义搜索** | [Cursor 的语义搜索评测](https://cursor.com/blog/semsearch)报告特定模型下的问答收益。[2026 年 7 月 21 日论坛答复](https://forum.cursor.com/t/what-do-you-think-about-cursor-removing-the-codebase-indexing-settings/165899)说明当时改用 Instant Grep 与文件读取 | 两份材料描述不同时间的产品配置，未在同一模型、仓库和查询集上直接比较两条路线 | 已知字面量先查精确匹配，概念模糊时可用语义检索补充。Top-K 排名不能证明某个符号不存在 |
| **LSP 诊断反馈** | [RefactorPlatform 表 1](https://arxiv.org/html/2609.04898v2)在 100 个 Python 多文件重构任务上对 `qwen3.6-flash` 作单次运行对照 | Descriptive、Base、Lazy 提示下，启用强制 LSP 诊断的通过率分别高 2、5、4 个百分点 | 该实验测诊断反馈。定义跳转和引用查询的精度需要另测 |

**[推论] 对 AI Agent 代码定位的工程启发**：
- **先走结构化层级定位，再决定是否开启自由探索循环**：任务目标明确时，优先按“文件索引 → AST 签名骨架 / 异构图多跳 → 目标行窗口”收窄范围，而不是默认全仓无界 `grep`（与 [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows) 及 [first-edit-economy-for-coding-agents](/concepts/first-edit-economy-for-coding-agents) 的 EVSI 探索停止边界一致）。
- **有测试时优先叠加动态信号**：纯静态图在动态派发、多态和配置驱动入口处存在盲区；当仓库具备可运行复现测试时，可借鉴 [AutoCodeRover](https://arxiv.org/html/2404.05427v3) 将测试覆盖与失败栈作为定位优先线索。
- **接口骨架与实现正文分离**：对仅提供调用契约的依赖模块，优先传入类/函数签名与类型定义；对修改目标区域输出最小 Diff 而非整文件重写。

## Repository intelligence layers

### 1. Indexing layer: 词法 → 句法 AST → 编译器语义（LSP / SCIP）

1. **词法检索**。[ripgrep](https://github.com/BurntSushi/ripgrep)可直接按模式搜索，默认过滤被忽略、隐藏和二进制文件。空结果只说明成功检查的范围内没有匹配。BM25 用来给匹配文档打分，例如 [SQLite FTS5 §5.1.1](https://www.sqlite.org/fts5.html) 的全文索引查询。不能把两者都视为无需预处理或保证延迟最低。
2. **句法结构**。[Aider RepoMap](https://aider.chat/2023/10/22/repomap.html)用 Tree-sitter 提取定义和引用，按任务预算提供签名与必要上下文。语法匹配可以筛选候选，但仅凭同名标识符无法确认它们指向同一个声明。
3. **定义与引用**。[LSP](https://microsoft.github.io/language-server-protocol/)规定编辑器与语言服务器如何通信，可请求跳转定义、查找引用。[SCIP](https://sourcegraph.com/blog/announcing-scip)是记录符号及源码位置等信息的索引格式。Sourcegraph 的 `scip-typescript` 使用类型检查器，`scip-java` 使用编译器插件。准确性取决于服务或索引器实现、构建配置和代码版本。协议本身不保证能解析动态入口。

### 2. Dependency graph layer

把文件、模块、导入关系、调用关系、继承关系或符号引用建成有向图（单类引用图见 [Aider RepoMap](https://aider.chat/2023/10/22/repomap.html)；多关系有向异构图见 [LocAgent](https://aclanthology.org/2025.acl-long.426.pdf)）。

作用：
- 把代码库从目录树转成依赖网络。
- 帮助识别核心文件、边界模块和高耦合区域。
- 为可视化、风险排序、多跳定位和上下文裁剪提供依据。

### 3. Centrality ranking layer

用 PageRank、degree centrality 或类似图指标识别“高影响节点”。例如 [Aider RepoMap](https://aider.chat/2023/10/22/repomap.html) 在文件引用有向图上运行图排序算法（结合当前对话已打开文件作为个性化重启权重），再按用户给定的 Token 预算（如 `--map-tokens`，默认 1k tokens）动态筛选出被最广泛引用的核心类与函数签名送入模型窗口。

作用：
- 接手陌生项目时，优先阅读高权重文件。
- 修改前识别潜在高风险区域。
- 给 agent 明确起始文件与固定预算下的全局接口骨架，而不是让它盲目搜索或塞入整文件源码。

注意：中心性高只表示结构影响大，不等于业务重要性一定最高；仍需要测试、Git 历史和人工判断校准。

### 4. Community detection layer

用社区检测识别代码图中的自然模块群。

作用：
- 辅助理解模块边界。
- 发现目录结构和实际依赖结构不一致的地方。
- 为重构、拆分、文档组织和 agent 任务分区提供线索。

### 5. Git intelligence layer（演化共变耦合与降噪边界）

只沿语法树或静态符号引用查找，可能漏掉没有直接引用的隐式契约（如配置文件、数据库迁移、跨语言 RPC Schema、文档与测试夹具之间的联动）。Thomas Zimmermann、Peter Weißgerber、Stephan Diehl 与 Andreas Zeller（ICSE 2004，*Mining Version Histories to Guide Software Changes*，[论文 PDF](https://thomas-zimmermann.com/publications/files/zimmermann-icse-2004.pdf)）用版本历史挖掘**演化/逻辑共变耦合**。按原文表 2–3 的导航实验（8 个项目），给定一处初始改动，ROSE 在文件级的平均召回率和精确率分别为 `26%` 与 `30%`，在函数或变量级分别为 `15%` 与 `26%`。这些结果支持把共变用于发现静态分析可能遗漏的候选关系，不等于已证实其能防止漏改。

作用：
- 找出经常一起变化的文件与跨层隐式依赖。
- 判断某个修改的潜在影响半径（衔接 [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence) 的影响半径审查）。
- 帮助区分“结构上相连”和“维护上相连”。

`[推论]` **共变分析降噪边界**：统计共变前须过滤全仓代码格式化、批量重命名、锁文件/依赖自动升级等超大提交，否则虚假高频共变会淹没真实信号；共变结果只能作为“受影响文件/测试候选提示”，不得自动触发无审查修改。

### 6. Dead-code candidate layer

死代码检测应输出候选，不应直接触发删除。

正确使用方式：
- 标记可能未使用的函数、文件或路径。
- 按安全度排序。
- 要求测试、静态分析和人工审查确认。
- 对生产脚本、插件入口、反射调用、CLI 入口、配置驱动代码保持保守。

### 7. Inline decision layer

把架构决策记录在靠近代码的位置，再自动汇总。

示例模式：
- `# DECISION:` 记录为什么这样设计。
- `# TECH_DEBT:` 记录已知债务和触发条件。
- `# SAFETY:` 记录不能随意修改的边界。

价值：决策离代码更近，不容易变成过期文档；同时又能被工具提取成全局 ADR 或项目上下文。

### 8. AI context generation layer（`AGENTS.md` / `CLAUDE.md` 实证边界）

判断常驻上下文有没有帮助，先区分文件由谁编写，再看实验如何定义完成。

- [Gloaguen 等，§4.1–4.3、表 2–3](https://arxiv.org/html/2602.11988v3)以补丁通过全部指定测试衡量任务解决率。相较无文件，**模型生成**的上下文文件在 SWE-bench Lite（300 题）与 CTXbench（138 题）上分别使平均推理成本增加约 20% 和 23%，解决率差异未达统计显著。只有 CTXbench 另测**开发者编写**的文件。其解决率高于模型生成文件（p = 0.038），相对无文件的差异未达显著（p = 0.21）。两组比较的对照不同。
- [Lulla 等，摘要、§3.1 和表 1](https://arxiv.org/html/2601.20404v2)用同一 Codex 配置在 10 个仓库的 124 个小型 PR 任务上配对运行。加入原有根目录 `AGENTS.md` 时，耗时中位数低 28.64%，输出 Token 中位数低 16.58%，按论文定义的总 Token 中位数反而略高。作者只随机抽查 50 个任务，检查改动是否非空、实质且与任务有关，未系统验证功能等价性。不能由此断言正确率不变或总费用降低。

`[推论]` **常驻文件与按需图谱的职责切分**：
- **应放入常驻 `AGENTS.md` / `CLAUDE.md`（短而硬）**：非标准构建/测试/验证命令、特殊工具链与环境前提、高风险禁止触碰边界、无法从代码自明推断的团队特异约定。
- **不应塞入常驻文件（改由按需仓库智能提供）**：冗长的目录树与静态仓库概览（易腐化且每轮缴纳上下文房租，见 [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance)）、全量源码解释、过长工具输出、未验证的死代码删除建议、一次性任务细节。
- 任何新增常驻规则应遵循“先做本地基线对照（成本、耗时与完成率），确认净收益后再保留”，避免用自动生成的长篇仓库摘要拖累上下文预算（参见 [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management)）。

## `[推论]` 参数化代码智能与上下文治理裁决矩阵（`R_loc / P_sym / H_ctx / C_co`）

`[推论]` 为将本页的索引分层、代码定位范式、演化共变与常驻上下文实证边界收束为可审计的工程契约，在为代码库引入检索工具、图索引或修改 `AGENTS.md` 时，可按以下四参数核对（不预设跨项目硬编码默认数值）：

| 参数符号 | 治理维度与评估口径 | 工程准入与切换边界 | 违背时的退化模式与处置动作 |
| :--- | :--- | :--- | :--- |
| `R_loc` | **定位召回与探索成本比**（目标文件/函数召回率 vs. 首次编辑前探索 Token 与轮次） | 存在明确锚点时先走精确检索（Agentic/Instant Grep）+ 层级漏斗（目录/索引 → AST 骨架/异构图 → 行窗口）并结合可运行测试（SBFL / 失败栈），满足 [first-edit-economy-for-coding-agents](/concepts/first-edit-economy-for-coding-agents) 的探索停止判据后再编辑；不默认建设高维护税的向量代码索引 | 无界全仓 `grep` 耗尽预算，或用向量 Top-K 替代精确检索导致无法判定“不存在”；应切换精确索引/结构化定位并记录回读与返工率 |
| `P_sym` | **符号解析精度**，区分句法匹配与对具体声明的引用 | 先用语法树定位候选。同名或重载有歧义时，经 LSP 查询语言服务，或查阅对应版本的 SCIP 索引。精度取决于具体实现、构建配置和代码版本 | 反射或配置入口仍可能漏检。标为 `unknown`，回查注册点、配置与测试，再决定能否修改或删除 |
| `H_ctx` | **常驻仓库上下文净效用**（引入 `AGENTS.md` / `CLAUDE.md` 后的任务完成率与端到端成本/耗时变化） | 优先保留非标准命令、安全红线与特异约定；用代表性任务对照增删前后的完成率、总成本与耗时，不能证明净收益的概览改为按需读取。保留项目要求的约束，不用论文平均成本作为删减阈值 | 常驻文件膨胀成易腐化的项目百科，挤压注意力并推高成本；按 [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance) 将概览下沉为按需查询 |
| `C_co` | **静动态联合爆炸半径**（静态依赖图影响面 $\cup$ 去噪后 Git 共变耦合候选） | 高风险或跨层变更前，除沿静态调用图追踪调用方外，用剔除超大格式化提交后的共变记录核查配置、Schema 与测试夹具是否遗漏同步（[ROSE，ICSE 2004](https://thomas-zimmermann.com/publications/files/zimmermann-icse-2004.pdf)） | 仅看单文件 diff 导致跨配置/跨语言契约断裂；将联合影响面作为 [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence) 的人工审查与回归测试输入 |

## AI Agent mapping

### Wiki

本页是概念层：回答“代码仓库如何成为 AI 可用的结构化知识层”。它不等同于 Repowise、Aider、SCIP 或 LocAgent 使用手册，也不直接授权安装工具或修改 AI Agent runtime。

### Coding workflow

对 AI Agent coding 任务的启发：
- 子任务开始前，先给 agent 起始文件和结构化上下文。
- 对陌生仓库，优先按层级或图谱生成按需摘要，而不是让 agent 全仓扫描或把长篇概览固化进常驻指令。
- 高噪音探索适合交给 subagent，主会话只接收核心文件、风险和验证建议。
- `AGENTS.md` / `CLAUDE.md` 应短而硬，聚焦非标准命令与红线，并经真实任务对照验证。

### Skill/reference mapping

跨工具、任务级的上下文装配可由目标项目已有开发方法或按需参考文档承接。只在目标入口明确且上下文可能过载时使用，不假定预装某个 Skill，也不要求新增静态分析门或多份重复规则。

## Relationship to existing concepts

- [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management) 关注减少无关上下文进入模型；本页补充“如何先把仓库压成高密度按需信号，并防止常驻上下文文件反噬预算”。
- [codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering) 说明 prompt、`AGENTS.md`、skills、MCP 和 automation 的分层；本页补充 `AGENTS.md` 的实证成本边界及底层代码智能支撑。
- [claude-code-practical-workflow-tips](/concepts/claude-code-practical-workflow-tips) 强调 coding agent 要能验证和拿到正确上下文；本页补充结构化仓库图谱与语义索引的分层选择。
- [first-edit-economy-for-coding-agents](/concepts/first-edit-economy-for-coding-agents) 关注有明确锚点时何时停止前置探索并执行最小编辑；本页提供压低前置探索成本的代码定位底座。
- [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 关注运行时接口与类型化契约；本页补充语言服务与符号索引（LSP / SCIP）在代码理解侧的对应边界。
- [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence) 强调按变更影响半径决定人工审查深度；本页的静态依赖图与 Git 共变耦合为其提供影响面识别依据。
- [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance) 治理常驻指令的上下文房租与重基线退役；本页补齐 `AGENTS.md` 场景下的一手实证依据。
- [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map) 是更上层的 LLM 工程总览；本页是 AI coding 场景下的仓库知识层。

## What to preserve, what not to preserve

保留：
- 词法、句法、符号引用与版本共变分别提供不同的定位线索。
- PageRank / centrality 与异构图多跳可辅助定位高影响文件，存在测试时优先结合动态故障定位信号。
- 社区检测可辅助识别模块边界，Git 共变关系（经超大提交降噪后）可提示静态图不可见的修改风险。
- 死代码检测只能作为候选发现。
- 源码邻近的架构决策标签可以降低 ADR 腐化。
- `AGENTS.md` / `CLAUDE.md` 应聚焦非标准约定与验收命令，而非堆砌静态仓库概览，并须经效果与成本对照。

不保留为核心知识：
- Repowise、SCIP 或 LocAgent 的完整安装教程。
- `itsdangerous` 示例细节。
- `safe_to_delete_threshold: 0.7` 这类工具默认值作为通用标准。
- 特定论文在 SWE-bench Lite / RepoEval / 124 个 PR 上的精确百分比作为跨仓库保证。
- 将 Repowise 或特定图索引器直接纳入 AI Agent 默认 coding workflow。
- 自动删除死代码或自动接受 AI 架构解释。

## Practical checklist

接手陌生项目或准备让 agent 处理大型仓库前：

1. 文本和语法树能否唯一定位目标？若需核对引用，语言服务或 SCIP 索引覆盖了哪些代码版本和构建配置？
2. 是否已通过层级漏斗、图排序或失败测试栈锁定高影响文件与主要模块边界？
3. 是否区分了静态依赖图与去噪后的 Git 共变耦合，避免漏改配置、Schema 或测试夹具？
4. 是否有可验证的测试/构建入口与源码邻近的架构决策/安全边界记录？
5. `AGENTS.md` / `CLAUDE.md` 是否仅保留非标准约定与验证命令，并已剔除高税负的冗余仓库概览？
6. 死代码候选是否经过测试、静态分析与人工审查，而不是直接删除？

## Limits

Repowise 文章的示例只覆盖较小的 Python 项目 `itsdangerous`；Context Compiler 文章也只报告两个较小 Python 仓库，以 naive full-repo dump 为基线，并用 `characters // 4` 估算 token。前述实验按各自数据集、模型、尝试次数和指标解释，未独立复现。厂商博客和论坛答复只说明相应时间的实现或评测，不能据此推定当前产品行为。

## Relations

- refines: [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering), [claude-code-practical-workflow-tips](/concepts/claude-code-practical-workflow-tips)
- related: [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [first-edit-economy-for-coding-agents](/concepts/first-edit-economy-for-coding-agents), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence), [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance), [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows)

