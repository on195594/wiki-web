---
title: Agent Experience Consolidation Loops
created: 2026-05-11
updated: 2026-12-01
type: concept
tags:
  - agent
  - memory
  - skills
  - knowledge-base
  - validation
  - workflow
  - multi-agent
  - closeout
sources:
  - raw/articles/venturebeat-anthropic-dreaming-ai-agents-2026-05-07.md
  - raw/articles/microsoft-research-evolib-evolving-knowledge-2026-07-30.md
  - raw/articles/xudong-han-self-evolving-agent-alloomi-2026-08-13.md
  - raw/articles/claude-warp-self-improving-agent-skills-2026-08-26.md
  - raw/papers/arxiv-2608-27454-wikiskill.md
  - raw/articles/anthropic-components-of-agent-memory-2026-11-07.md
  - docs:https://arxiv.org/abs/2504.13171
  - https://stanford.edu/~jlmcc/papers/McCMcNaughtonOReilly95.pdf
  - https://pubmed.ncbi.nlm.nih.gov/7624455/
  - https://pubmed.ncbi.nlm.nih.gov/10963596/
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC4588064/
  - https://arxiv.org/html/2611.21648v1
  - https://arxiv.org/abs/2602.16313
  - https://arxiv.org/html/2602.16313v1
  - https://arxiv.org/abs/2504.19413
  - https://arxiv.org/html/2502.12110v11
  - https://wal.sh/research/2026-agent-memory-systems/
  - https://arxiv.org/abs/2410.10813
  - https://arxiv.org/html/2410.10813v1
  - https://arxiv.org/html/2602.17692v2
  - https://arxiv.org/html/2608.28978v1
  - https://arxiv.org/abs/2606.24322
  - https://arxiv.org/html/2606.24322
  - https://arxiv.org/html/2609.25054v1
  - https://arxiv.org/abs/2610.30698
  - docs:https://www.langchain.com/blog/knowledge-factory
status: stable
description: 定义 Agent 经验固化闭环：从现场缺口捕获到离线对账与分层路由，结合互补学习系统（CLS）、Sleep-Time
  Compute、记忆再巩固、CL-Bench 1.0 及六项治理裁决矩阵。
volatility: medium
verified_at: 2026-11-25
review_by: 2027-03-25
aliases:
  - experience-consolidation-loop
  - agent-experience-consolidation
  - 经验固化闭环
  - Agent离线记忆巩固
---

# Agent Experience Consolidation Loops

## Summary
Agent experience consolidation loop 是让 Agent 从历史任务、失败、成功路径和用户纠正中提取可复用经验，并按层职责路由至 memory、skills、公共 Wiki、项目状态、evaluator 或 runtime automation 的闭环——目标不是把更多历史塞进上下文，而是将经验转化为可审计、可验证的未来支撑。

一句话原则：**不要把所有历史经验直接写进 memory 或公共 Wiki；先复盘，再按职责与公开边界路由。** 在线捕捉重要信息、离线依据原始观察对账与选择性维护的分工见下文。私有状态、会话记录、执行记录和一次性 closeout 仍留在原有私有或项目载体；只有适合公开且长期可复用的发现才编译进对应正式页面。

经验既可成为执行者的任务技能，也可成为构建者的支持设计原则并落实为工具、状态或验证机制；两类用途须分别评估，机制与证据范围见 [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills)。

章节路由：`Source anchor` · `Online capture and offline consolidation` · `Core pattern` · `Anti-patterns` · `[推论] 参数化经验固化与技能治理裁决矩阵（B_act / P_skill / G_promo / I_rev / I_taint / I_retract）` · `Relations`

## Source anchor
- **离线文本复盘（Dreaming）**：[venturebeat-anthropic-dreaming-ai-agents-2026-05-07](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/venturebeat-anthropic-dreaming-ai-agents-2026-05-07.md) 报道的 Claude Managed Agents `dreaming` 并非权重训练，而是离线回顾历史 session 与 memory，提炼 plain-text notes / playbooks 供后续会话复用。
- **区分经验归档与知识演化**：[microsoft-research-evolib-evolving-knowledge-2026-07-30](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/microsoft-research-evolib-evolving-knowledge-2026-07-30.md)（EvoLib）从成功轨迹提炼技能、从失败提炼反思，经整合与动态加权持续演化知识库；[xudong-han-self-evolving-agent-alloomi-2026-08-13](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/xudong-han-self-evolving-agent-alloomi-2026-08-13.md)（Alloomi）提供筛选轨迹做 LoRA、回放与教师蒸馏的权重后训练对照（CL-Bench 基线与核验块归口 [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills)）。
- **状态可逆与证据保留分离**：[arxiv-2608-27454-wikiskill](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/papers/arxiv-2608-27454-wikiskill.md)（WikiSkill）区分不可变执行轨迹、持续累积的 Wiki 知识与可回滚 Skill 状态——回滚候选 Skill 时保留支撑后续搜索的证据与拒绝原因。
- **PR 控制面文件化闭环**：[claude-warp-self-improving-agent-skills-2026-08-26](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/claude-warp-self-improving-agent-skills-2026-08-26.md)（Warp）由内层 Base Skill 执行任务，外层 Improver Skill 对照 PR/Issue 人工反馈生成小粒度 Skill diff 交由人类 PR 审批合并（无准确率或审核工时定量数据，仅作企业实践证据；本地演化动作须允许 `add / delete / replace / merge / move / split / retire / keep`，`[推论]` 不改变既有层间路由与审批边界）。

## Online capture and offline consolidation

[anthropic-components-of-agent-memory-2026-11-07](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/anthropic-components-of-agent-memory-2026-11-07.md) 明确了跨会话知识（广义 memory，不含权重更新）的时间分工：在线执行时轻量捕获显著观察；离线 dreaming 再回看原始记录以纠偏、重组知识表示或调整后续注入。其理论与计算映射包括三层：

- **互补学习系统（CLS）**：McClelland、McNaughton & O'Reilly（1995，[论文 PDF](https://stanford.edu/~jlmcc/papers/McCMcNaughtonOReilly95.pdf)，[PubMed 7624455](https://pubmed.ncbi.nlm.nih.gov/7624455/)）指出海马体以快速稀疏正交表征完成单次情景编码防覆盖，新皮层通过慢速交错回放提取跨样本语义与程序规律；单次轨迹大步长直写共享层会触发灾难性干扰（见 [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills)）。
- **离线睡眠计算（Sleep-time Compute）**：Lin、Snell 等（2025，[arXiv:2504.13171](https://arxiv.org/abs/2504.13171)）在交互间隙预整理上下文，于 Stateful GSM-Symbolic / AIME 上将同准确率测试期推理算力削减约 `5×`，在 Multi-Query GSM-Symbolic（单上下文 10 查询、测试期单价按睡眠期 10 倍计）下将题均成本降低 `2.5×`（至约 `40%`），收益取决于**未来查询可预测性**（测试期节省不等于含离线预计算的总成本同幅下降）。
- **记忆再巩固与三阶段维护**：Nader 等（2000，[PubMed 10963596](https://pubmed.ncbi.nlm.nih.gov/10963596/)；[2015 综述 PMC4588064](https://pmc.ncbi.nlm.nih.gov/articles/PMC4588064/)）证实提取后的记忆可重获可塑性（不意味每次检索均失稳或必然纠错）。`[推论]` 工程上对应三阶段闭环：在线 `session / trajectory` 快速捕获 → 离线受查询可预测性约束的对账整合 → 后续调用遭遇报错、回归或纠正时触发证据重核（[hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance) 的 `Rebase`）。

### Hypothesis testing and rule verification across model generations (CL-Bench 1.0)

[anthropic-components-of-agent-memory-2026-11-07](https://github.com/on195594/wiki/blob/43b732495e513e8cd1755a4e2ed19e25e262bc27/raw/articles/anthropic-components-of-agent-memory-2026-11-07.md)（Figure 3 & 5）在 CL-Bench 1.0 数据库长程问答（30 道连续独立会话题，共享持久记忆目录）中对比了无状态基线与启用记忆目录的均值奖励：
- **仅存未验证猜测（`Sonnet 4.6`：`0.330` $\to$ `0.364`）**：模型答错后散落未检验猜想且主动读记忆不足半数回合；显式提示“先读记忆并验证假设”后升至 `0.641`（`+76%`）。
- **确认标记与状态区分（`Sonnet 5`：`0.306` $\to$ `0.610`；`Opus 4.7`：`0.383` $\to$ `0.700`）**：`Sonnet 5` 约 `9/10` 回合主动读记忆并按判分器确认纠错；`Opus 4.7` 聚合成单一参考文档并区分 `checked` 与 `unconfirmed`。
- **规则+证据+陷阱闭环与刚性禁令反噬（`Opus 5`：`0.564` $\to$ `0.828`；`Sonnet 5.5`：`0.644` $\to$ `0.833`；`Opus 5.5`：`0.655` $\to$ `0.838`）**：高分条目同时记录可复用规则、如何确认规则成立的依据、历史答案与陷阱警告；人为强制“只准记失败（`record only failures`）”反而使 `Opus 5` / `Opus 4.7` / `Sonnet 4.6` 增益变化 `-0.234` / `-0.150` / `-0.020`。

`[推论]` 经验沉淀须严格区分“未验证猜想”与“带证据和反例陷阱的已确认规则”，并按模型代际实测约束粒度，避免盲目施加僵化内容禁令。

### Capture less, but preserve what cannot be cheaply recovered

宝可梦单次运行对比中，Sonnet 3.7 反复记录屏幕随时可读的瞬态而挤占行动，Fable 5 聚焦保存策略与自发现规律。`[推论]` 应优先沉淀难以廉价重获的规律，避免重复归档易变瞬时状态；当前进度仍属项目状态而非公共 Wiki。

### Reconcile notes against observations, not against another summary

- **正向纠偏与细节污染反例**：月见山案例中离线核对原始 transcript 修正了写反的地标方向；但 Eric Zou（2026-10，[*Can an LLM dream?*，arXiv:2611.21648](https://arxiv.org/html/2611.21648v1)）在固定权重 Claude Opus 5.5 的 30 次运行（10 条件 × 3 组历史）中测得：不重写召回率 `14 ± 4%`、干净重写升至 `76 ± 5%`（可滤除《白鲸》无关噪声），一旦混入似是而非的错误细节（Detail Corruption），离线重写会将错误细节固化进持久记忆（即使另轮含正确值），使对应题正确率从 `75%` 跌至 `40%`（40% 污染下总召回降至 `60 ± 4%`）。
- **`[推论]` 冲突保留守则**：离线对账必须区分环境/工具真实观察与模型历史推断；跨轮出现冲突值时保留冲突标记与出处指针，严禁重写模型静默择一覆盖。

### Organize for the task, and avoid shared-page write collisions

合同任务从“多 Agent 并发写共享表”改为“每份合同独立页、单写入者并逐字引述条款”后，简报达标率由 `72%` 升至 `100%`；Figure 15 跨会话 dreaming 进一步将首轮 38 页（225 链接）中指向 `escrow-agreement` 的 **9 条死链**重指向规范页 `buyer-form-escrow-agreement` 并扩至 41 页（278 链接）。`[推论]` 需精确措辞时应按证据单元单写者建页，跨会话构库须配合离线二阶段断链对账与规范页重指向（见 [hermes-knowledge-base-operating-flow](/concepts/hermes-knowledge-base-operating-flow) 与 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)）。

### Maintain selectively; do not promote every reflection

在线记笔记分散注意力，全量高频巡检亦不现实。`[推论]` 维护应支持纠正、合并、删除与下沉，仅在未来净收益明确时晋升至默认注入层（取舍与预算见 [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)、[hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)）。

### 记忆写入策略与影响范围

五类写入演化范式——反应式 CRUD（[Mem0](https://arxiv.org/abs/2504.19413)）、自组织原地演化（[A-MEM](https://arxiv.org/html/2502.12110v11)）、双时态图（Zep/Graphiti）、主动离线巩固（[wal.sh 2026](https://wal.sh/research/2026-agent-memory-systems/)）与类型化溯源图（[P-Mem，arXiv:2609.25054](https://arxiv.org/html/2609.25054v1)）——统一由 [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks) 维护。`[推论]` 离线整理产物须以版本化快照或读时覆层经回归门禁生效，禁覆写原始证据基底；审计场景优先采用双时态失效或类型化溯源图（保留 `contested` 冲突态，见 [hermes-memory-governance-notes](/concepts/hermes-memory-governance-notes)），严格隔离状态覆写键与累加事件键。

## Core pattern

### 1. Collect historical task evidence
从真实证据（已完成轨迹、工具与测试输出、用户纠错、重复故障、成功工作流、项目 closeout、评审记录与事故恢复证据）出发而非抽象空想。证据可取自 `session_search`、日志、git diff 或测试产物，但私有或一次性材料仅在原授权内复盘，唯有去标识化且具长期公共价值的结论可编译入对应正式页。

#### 从重复任务中发现知识缺口
Harrison Chase 在 [《How to build a knowledge factory》](https://www.langchain.com/blog/knowledge-factory)（LangChain，2026-11-21）中将反馈前移至执行现场（如营收报告示例中：BigQuery 列名变更改取数指南、新标题要求改写作 Skill、ARR 口径留 Wiki、实时营收现查数据库）。`[推论]` 可在重复工作流现场记录“卡点、依据与受影响知识单元”，核实后精准修补对应载体（原文属未量化成本的厂商示例，不推出定时策展或自动写回）。

### 2. Detect recurring failures and successful workflows
聚焦能改变未来行为的高信噪比模式（同类错误复发、显著降返工的验证步、反复被纠正的边界、跨项目稳定复用的流程或工具组合），过滤低价值噪声（一次性进度、临时路径、单次 PR/commit 状态、无复用新闻与未验证宣传）。

### 3. Convert lessons into reusable artifacts
按调用形态封装：**memory**（短小稳定的常驻事实）、**skill**（可重复方法、坑点与验证步）、**wiki concept / query**（符合公开边界的跨项目模式或带时效能力判断）、**project context / closeout**（局部规则与一次性收尾，留项目或 Git 历史）、**evaluator rubric**（合格判据）及 **cron / runtime automation**（低噪可回滚的获批流程）。

### 3a-3e. Deeper topics (split into sub-pages)
- [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills)：覆盖整合/加权/取代/拒绝演化、外部闭环 vs 权重后训练，以及任务技能（指导 Target）与支持设计元技能（指导 Builder）的独立评估边界。
- [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state)：覆盖 Skill 命中/应用/成功三阶漏斗、可回滚状态机与持久拒绝证据分离，以及跨 `model × harness` 迁移复验。

### 4. Route by layer responsibility
核心治理在于按层路由而非全量堆积：纠错晋升须遵循 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)（先任务可审阅性设计，见 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules#反馈之前按可审阅性设计任务范围)，再经泛化与验证推广）；凡接触不可信外部输入的轨迹受 [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense) 约束，未核验来源信任等级与隔离命名空间前严禁自动晋升至 `memory` 或活跃 `skill`。

```text
lesson candidate
→ Always-needed compact stable fact? → memory
→ Repeatable verifiable procedure? → skill / project gate
→ Public-eligible durable pattern or dated assessment? → corresponding wiki concept / query
→ Private, project-local, or one-off closeout? → authorized session/project carrier or Git history (not public wiki)
→ Quality gate or scheduled low-noise check? → evaluator rubric / approved cron (read-only first)
→ Otherwise → leave in session history
```

执行铁律（参考 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)、[hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)、[hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)）：所有经验沉淀必须明确未来复用场景、保留 provenance 与回滚路径；只读复盘可先行，写入持久层须经真实验证与单独批准。

### 5. Reuse and 6. Revalidate / prune stale lessons
沉淀内容须通过 memory 注入、`skill_view`、回答前 Wiki 检索、项目上下文加载、子代理交接或 Rubric 复用进入后续执行闭环，否则仅属死档；同时定期巡检 Skill 可用性、过期负向断言、重复陈旧 memory、更优 Wiki 结论及自动化回滚路径（`2026-05-11 / v0.13.0` 历史能力快照不代表目标版本现状，通用能力评估见 [hermes-agent-experience-consolidation-capability-assessment](/queries/hermes-agent-experience-consolidation-capability-assessment)，执行验证与多代理边界见 [agent-self-validation-loops](/concepts/agent-self-validation-loops) 与 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）。

## Anti-patterns
- 把每篇文章都变成一个 skill，或把未经验证的外部产品概念写进 memory。
- 把所有 session 复盘结果直接塞进 `MEMORY.md`，或用“Dreaming”包装不可审计的自动自改。
- 让 cron 无人确认地修改 durable knowledge layers。
- 把一次任务的进展日志当作长期经验。
- 以“经验固化”或“保留证据”为由，把私有状态、会话记录、执行记录或一次性 closeout 写入公共 Wiki。
- 用多 agent 取代明确验收标准。
- `[推论]` 强行合并适用边界不同的相似知识，或让同一模型包办提炼、加权与自评验收。
- `[推论]` 将单一阶段指标（命中率/使用率/单次成功）当作全周期质量，或误把 LLM 摘要/离线 dreaming 当作抗投毒与事实核验防线。

## [推论] 参数化经验固化与技能治理裁决矩阵（`B_act / P_skill / G_promo / I_rev / I_taint / I_retract`）

`[推论]` 整合本页 CLS 分工与 [hermes-memory-governance-notes](/concepts/hermes-memory-governance-notes)、[agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state)、[agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills) 及 [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense)，记忆留存与候选规则晋升按以下三项判据与三项状态不变量核对（无硬编码全局默认阈值）：

| 参数符号 | 治理维度与数学定义 | 门禁裁决条件 | 违背退化与处置 |
| :--- | :--- | :--- | :--- |
| $B_{\text{act}}$ | **基础激活与扇出信噪比**：<br>$A_i = \ln(\sum_{j=1}^{n} t_j^{-d}) + \sum_{j \in \mathcal{C}} W_j (S_{\max} - \ln \text{fan}_j)$ | 常驻 `memory` 须跨任务高频激活且单句高密度；控制同触发线索候选数 $\text{fan}_j$ | **扇出稀释与常驻膨胀**：塞入长篇或重叠条目致检索暴跌；合并同责项或下沉 `wiki` |
| $P_{\text{skill}}$ | **技能漏斗执行增益**：分别度量命中率、实质使用率与外部验证成功率差值（见 [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state)） | 须做启停端到端对照；跨 `Skill × model × harness` 独立复验，区分被动 QA 与行动闭环（[MemoryArena，arXiv:2602.16313](https://arxiv.org/abs/2602.16313)） | **高命中低转化与负迁移**：把检索命中或 QA 分当作行动闭环率，或小模型规则迁入强模型冲突；重做留出集验证 |
| $G_{\text{promo}}$ | **晋升净效用门禁**：<br>$G_{\text{promo}} = \Delta \hat{\mu}_{\text{held-out}} - \lambda_{\text{neg}} R_{\text{regress}} - \lambda_{\text{cost}} \Delta C_{\text{token}} > 0$ | 冻结基线、原故障与邻近反例零回归（配对置信下界 $\operatorname{LCB}_{1-\alpha}$，见 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)）；升级 $M_{t+1}$ 时做反向消融 $\Delta U$（[hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance)） | **单点过拟合与库漂移**：因单次失败盲目加规则挤占预算或致邻近回归；拒绝晋升，留作局部 fixture |
| $I_{\text{rev}}$ | **可逆技能与持久证据分离**：<br>$S_{k+1} = \text{Rollback}(S_k, s_{\text{cand}}),\; W_{k+1} = W_k \cup \{e_k, \text{reason}_k\}$ | 回退时仅在 $S_k$ 仍合乎授权与信任门禁时恢复；轨迹证据 $e_k$ 与拒绝原因按保留政策留在 $W_{k+1}$ | **回滚失忆**：回滚时连带删去测试与拒绝原因致重复踩坑；严格分离活动层 $S_k$ 与证据层 $W_k$ |
| $I_{\text{taint}}$ | **写入来源防洗白**：完整性格 $\text{untrusted} \sqsubset \text{agent} \sqsubset \text{trusted}$ 上 $D(\tau(x)) \sqsubseteq D(x)$ | 按已鉴权通道绑定权限（[TMA-NM，arXiv:2606.24322](https://arxiv.org/abs/2606.24322)），阻断自摘要、工具回显与伪多源洗白；单次确认不赋予会话永久提权 | **来源洗白提权**：外部内容改写为自有笔记后触发高危操作；保留来源格标签并要求独立可信印证或单次授权（不覆盖跨代理共享记忆与纯回答偏置） |
| $I_{\text{retract}}$ | **溯源级联撤回**：撤回上游证据后所有依赖派生版本停止服务 | 追踪 `证据 → memory/reflection/skill` 派生边，隔离默认召回、缓存与旧快照；仅用剩余合规证据重算验证后重开 | **删源留毒与回滚复活**：只删原始日志未停派生召回或回滚至含毒快照 |

`[推论]` **撤回与长期回归边界**：时效过期不等同于权限撤回（墓碑不留被撤回原文；记忆依赖闭包参考 [Agentic Unlearning](https://arxiv.org/html/2602.17692v2)，[Selective Forgetting](https://arxiv.org/html/2608.28978v1) 仅属评分剪枝）。离线巩固回归除覆盖 [LongMemEval（arXiv:2410.10813）](https://arxiv.org/abs/2410.10813) 五维能力外，须同测**控制面治理状态完整性**（[Governance-State Corruption，arXiv:2610.30698](https://arxiv.org/abs/2610.30698) 配对故障实测下游正确率跌数十个百分点；基准全表见 [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks)），并核对当前值命中率、缺证拒答率与历史时点查询准确性（见 [llm-summary-identification-step](/concepts/llm-summary-identification-step)；全页文献已于 `2026-11-25` 在线核对，未本地复现代码）。

## Relations

- supersedes: [hermes-agent-experience-consolidation-capability-assessment](/queries/hermes-agent-experience-consolidation-capability-assessment)
- depends_on: [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)
- related: [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks), [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state), [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills), [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-knowledge-base-operating-flow](/concepts/hermes-knowledge-base-operating-flow), [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [hermes-memory-governance-notes](/concepts/hermes-memory-governance-notes), [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [llm-summary-identification-step](/concepts/llm-summary-identification-step)

