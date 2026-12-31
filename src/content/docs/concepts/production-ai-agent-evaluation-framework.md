---
title: Production AI Agent Evaluation Framework
created: 2026-05-15
updated: 2026-12-26
type: concept
tags:
  - agent
  - evaluation
  - validation
  - monitoring
  - harness
  - workflow
sources:
  - raw/articles/towardsdatascience-production-ai-agent-evaluation-harness-2026-05-13.md
  - raw/articles/machinelearningmastery-tool-selection-ai-agents-2026-07-06.md
  - raw/articles/kdnuggets-llm-latency-inference-cost-2026-07-18.md
  - raw/articles/langchain-similarweb-long-form-agent-report-evaluation-2026-07-29.md
  - raw/articles/towardsdatascience-tool-calling-agent-debugging-2026-08-06.md
  - raw/articles/medium-kritnandan-prompt-engineering-ai-product-2026-08-09.md
  - raw/articles/machinelearningmastery-agent-regression-tests-2026-08-17.md
  - raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md
  - raw/articles/rrsi-harness-search-regularization-2026-09.md
  - raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md
  - raw/articles/nature-rag-multi-agent-structural-health-monitoring-2026-10-15.md
  - raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md
  - concepts/agent-evaluation-rubric-calibration.md
  - docs:https://www.langchain.com/blog/the-agent-lake
  - https://www.langchain.com/blog/building-agent-memory-openwiki-graphs
  - https://motherduck.com/blog/jev-analytics-use-cases/
  - https://arxiv.org/html/2406.12045v1
  - concepts/production-agent-evaluation-baselines.md
  - concepts/repeated-measures-statistical-power-for-ai-evaluation.md
  - concepts/stateful-agent-environments-and-grounded-verification.md
status: stable
description: 按检索、生成、行为和运营四层定位生产 Agent 失败，区分轨迹与结果分母，并在发布比较中检查样本、裁判、质量和成本。
aliases:
  - agent-evaluation-framework
  - 生产级AI-Agent四层评估框架
  - 检索生成行为与运营评估门禁
volatility: medium
review_by: 2027-02-14
verified_at: 2026-11-02
---

# Production AI Agent Evaluation Framework

## Summary
先定义用户要完成的任务和可回读的结果，再分检索、生成、行为和运营四层定位失败。上线前用已知案例验证能否检出错误，上线后按真实流量抽查漏判。比较版本时，先核对计数单位、裁判和任务分布是否可比。

四层划分沿用 [towardsdatascience-production-ai-agent-evaluation-harness-2026-05-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-production-ai-agent-evaluation-harness-2026-05-13.md) 的实践框架。工具调用排障见 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)，重复故障如何转成回归用例见 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation)。

章节路由：`Core principle` · `Evaluation layers` · `部署前结构回归与 RAG 决策敏感性边界（子页导航）` · `Phased implementation` · `Production baselines and source thresholds` · `Rubric calibration` · `[推论] 参数化评估与门禁裁决矩阵（N_eff / J_judge / Δ_NI / C_amort）` · `What to preserve, what not to preserve` · `AI Agent mapping` · `Relations`

## Core principle

一个多步任务可以同时出现多个问题。例如，检索漏掉新条款，模型忠实复述了已失效的旧条款，工具又按错误结论完成操作。分别记录取到的证据、生成的主张、实际状态变化与付出的成本，才能确定该修哪一层。

### Prompt plateau as a failure-layer signal

[medium-kritnandan-prompt-engineering-ai-product-2026-08-09](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/medium-kritnandan-prompt-engineering-ai-product-2026-08-09.md) 描述的抽取任务在多轮改写提示后得分变化很小。**[推论]** 此时可固定输入按失败样本逐项查证。字段缺失先查原文是否可见，产品编号虚构可查真实目录，工具参数错误可查 Schema。合法字符串仍可能编造，结构通过只覆盖结构约束。该案例无法确定通用的停止线或重试次数。

## Evaluation layers

### 1. Retrieval layer
用于评估 RAG、知识库查询、文档搜索等上下文获取质量。

检查项：
- Context Relevance：取回片段是否与用户问题相关。
- Context Recall：是否取回了回答所需的全部关键信息。
- Context Precision：最相关片段是否排在前面。
- Retrieval Latency：检索阶段是否拖慢整体响应。
- Citation / Evidence Consistency：同题多次作答引用了多少相同证据。[LangChain 的 OpenWiki 实验（How we configured our experiment）](https://www.langchain.com/blog/building-agent-memory-openwiki-graphs) 对合成保险库的 80 道简单题和 50 道跨文档题各问三次，按题计算三次引用集合的平均成对 Jaccard 相似度。作者另用事实清单评答案与引文。三个集合的重合度不能代表答案正确率。

遇到条款冲突时，先查是否取回了适用版本及其出处。多次稳定引用过期条款仍会答错。不同入口下的证据覆盖与实际引用如何区分，见 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence) 和 [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark)。

### 2. Generation layer
用于评估模型最终回答是否可靠、贴题、少幻觉。

检查项：
- Answer Faithfulness：回答中的原子事实是否被上下文支持。
- Answer Relevance：回答是否真正回应了用户问题。
- Hallucination Rate：回答是否编造事实、数字、人名或不存在的依据。

**[推论]** 先约定按主张还是按回答计数。例如，两条回答各含五项主张，只有第一条回答中的一项缺乏依据。按主张计占 1/10，按含此类问题的回答计占 1/2。证据未覆盖与已查明的事实错误也要分开。

### 3. Agent behavior layer
用于评估多工具、多步骤、目标导向 Agent 的过程质量。

检查项：
- Tool Selection Accuracy：是否为当前意图选择了正确工具。
- Tool Execution Success：工具调用参数、格式、返回是否成功。
- Multi-Step Coherence：多步执行是否保持逻辑、状态和目标一致。
- Multi-Agent Baseline Delta: 多智能体相对单智能体是否有可验证的增益。
- Coordination Cost: 额外消息、Token、调用、延迟和合并成本是否超过收益。
- Error Correlation: 多个 Agent 是否重复同一种错误，导致“多数意见”被误当成独立证据。

**[推论]** 同一任务集合上先测单智能体，再比较协作版本的任务结果、共同错误和额外开销。[nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md) 的基准结果不足以给其他工作流设定固定路由阈值。

#### Tool selection evaluation must separate stages

[ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture) 补充了工具选择评测的拆分方式。不要只记录“最后是否调用成功”，至少区分：目标工具是否进入候选集、首次选择是否正确、参数是否有效、执行是否成功，以及任务最终是否完成。对比全量工具面、静态收窄 toolset 和动态 Top-K 时，还应同时记录输入 Token 与端到端延迟，防止只优化 Prompt 长度却增加路由器成本或错召回。

#### Tool-call debugging evidence chain（子页导航）

[towardsdatascience-tool-calling-agent-debugging-2026-08-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-tool-calling-agent-debugging-2026-08-06.md) 将单次工具调用拆为 `model_request`、`schema_validation`、`tool_execution`、`result_compaction`、`error_path` 和 `final_answer` 六个可独立归因的证据阶段，衔接 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 与 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation)；完整阶段说明、边界案例与排障回放约定已拆入子概念页 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)。

#### Broad scoring, conditional diagnosis

[MotherDuck，Jev 案例 1 的判分表和 SQL 示例](https://motherduck.com/blog/jev-analytics-use-cases/) 区分三个分母。完成度覆盖所有轮次，效率只看有工具调用的轮次，工具错误归因只看失败调用。低分才进一步分类失败模式或主要浪费。离线对比每个模型只有 12 个案例，作者建议扩大评测后再决定是否换模型。

**[推论]** 报告条件诊断结果时同时给出触发比例。低分轮次中某类故障的比例无法直接当作全流量故障率。示例评分输入会截断请求、轨迹和回答，需回读原始记录并抽查高分轮次。如何避免把必要核验误罚为浪费见 [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration)。

### 4. Production layer
用于评估系统是否可持续运行。

检查项：
- Cost per Query / Cost per Correct Answer：分别按查询数、正确回答数分摊费用。[OpenWiki 实验的成本说明](https://www.langchain.com/blog/building-agent-memory-openwiki-graphs) 明确排除了编译开销，复用频率低时应另算维护与编译成本。
- P99 Latency：看尾部请求能否按时完成，同时披露未完成和超时请求的处理方式。

#### 生产评估：轨迹与任务结果的关联

Sam Crowder 在 LangChain 的 [The Agent Lake](https://www.langchain.com/blog/the-agent-lake)（2026-11-24，*What is in the agent lake* 一节）将运行轨迹（trace，记录 Agent 做了什么）与任务结果（outcome，记录观察到的结果）分开。单轮点踩可关联一条轨迹，整段对话评分可关联一个会话（thread）；同一个会话可以促成多个 PR 合并，一个 PR 也可能由多个会话共同促成。

- **[推论] 按指标对象计数，不按关联条数计数。** 结果独立记录，再关联到有关的轨迹或会话。例如按合并的 PR 数量统计时，同一 PR 即使关联两个会话也只计一次；若统计会话成功率，则明确定义哪些会话进入分母和什么算成功。关联本身不证明哪个会话造成了结果。
- **[推论] 保留证据来源和观察范围。** 区分外部系统状态、用户反馈、人工标注和模型评分。仓库回读确认 PR 已合并，只证实这一外部状态；模型判断“任务已完成”是代理信号，不能和实测结果混作同一个成功率。未观察到结果应标为未知，不自动计作失败；能回读终态的场景参见 [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification)。

## 部署前结构回归与 RAG 决策敏感性边界（子页导航）

围绕部署前八类结构回归探针、工具调用六步调试证据链，以及检索上下文引发决策数值变化与质量增益的区分清单，已独立维护于子概念页 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)，核心约束包括：

1. **部署前八类结构回归探针**（[machinelearningmastery-agent-regression-tests-2026-08-17](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-agent-regression-tests-2026-08-17.md) 及 2026 协议级混沌实证扩展）：按系统能力条件触发上下文丢失与检索退化、工具执行幂等性、指令覆盖与注入、结构化输出依从性、部分成功与 HTTP 200 静默截断、非终止与有界编排、RAG 与参数记忆冲突、状态恢复与一致性八类探针；作为 [agent-development-lifecycle](/concepts/agent-development-lifecycle) 的 Test → Deploy 检查入口，仅在捕获真实本地失败时通过 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation) 固化“原失败案例 + 相邻反例”。
2. **RAG 决策敏感性不等于质量增益**（[nature-rag-multi-agent-structural-health-monitoring-2026-10-15](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/nature-rag-multi-agent-structural-health-monitoring-2026-10-15.md)）：检索上下文导致的风险或得分变化在缺乏独立真实值时只代表输出差异与上下文敏感性，不能冒充准确率提升或安全确认；职责分离与上下文信任边界分别衔接 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) 与 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)。

## Phased implementation

### Phase 1: Pre-launch
按任务能力选择失败案例。检索任务核验关键证据的召回、排序和回答忠实度。涉及写入的任务还要验证授权、必要确认和实际终态。

### Phase 2: Soft launch
按真实意图分组抽查，检查错误工具选择、无依据主张和未观察到结果的比例。将能复现的新故障加入离线回归。

### Phase 3: Production stable
持续跟踪任务成功、延迟、成本和工具调用分布。遇到变化，回到同一版本的轨迹和结果，区分流量构成、系统表现与评分标准的变化。

## Production baselines and source thresholds

[production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) 维护分段计时、缓存用量、全周期成本和可比条件。外部案例中的目标值需结合本地服务承诺和失败代价重新确定。

## Rubric calibration

能由代码核验的规则先用确定性检查。若总分与逐例证据冲突，固定被评输出，先检查裁判、可见证据和评分标准。评分器选择、未评分样本与裁判回归见 [评分器选择与可审计 Rubric](/concepts/agent-evaluation-rubric-calibration#评分器选择与可审计-rubric)。

## [推论] 参数化评估与门禁裁决矩阵（`N_eff / J_judge / Δ_NI / C_amort`）

以下是版本比较的四项检查，按任务选择适用项。公式、假设和诊断示例由对应子页维护。

| 检查项 | 作决定前要回答的问题 | 解释与方法 |
| --- | --- | --- |
| 样本 `N_eff` | 要解释这批固定题的采样波动，还是要推广到新任务？同题跨版本是否配对，同源题是否成簇？ | [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation) |
| 裁判 `J_judge` | 人工复核覆盖了哪些输出？若用二值裁判反推通过率，两类错误率能否跨版本沿用？ | [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration) |
| 质量 `Δ_NI` | 比较的是单次成功还是重复成功？事先允许多大退化？区间若不能排除该退化，非劣效尚未证实。 | [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) |
| 成本 `C_amort` | 汇总的是同一周期的全部费用吗？失败重试、离线编译和评测是否计入？正确数来自全量判定还是抽样估计？ | [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) |

**重复成功也受判分范围限制。** [τ-bench v1 §3 的 Reward 与 Pass^k metric](https://arxiv.org/html/2406.12045v1) 同时检查数据库终态和应向用户提供的信息。作者指出，漏掉用户确认仍可能拿满分。同一任务独立同分布运行 `k` 次，`pass@k` 考察至少成功一次的概率，`pass^k` 考察每次都成功的概率，两者再分别跨任务取平均。若动作需要确认，应另查确认记录。状态重置和有限样本估计见 [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification)。

## What to preserve, what not to preserve

保留能复现判定的评测输入、系统和评分器版本、实际输出、结果依据及遗漏范围。对外报告区分离线回归、线上抽检与受控对照。特定文章的任务数、经验阈值和工具选型仅适用于其背景。

## AI Agent mapping

### Wiki
本页是概念层：回答“生产 Agent 应该评估什么”。它不直接授权修改 AI Agent runtime、skills、cron、MCP 或 gateway。

### Skill/reference candidate
将方法写进项目工作流前，先验证它能区分本项目的已知故障和相邻合法行为。

### Local checklist candidate
按任务选择可观察的检查。例如，文件编辑后回读内容，工具写入后核对目标状态，研究回答将关键结论对应到证据。无法确认的部分单列。

### Relationship to existing concepts
- [agent-self-validation-loops](/concepts/agent-self-validation-loops) 关注单个任务如何通过目标、反馈、迭代完成自我验证。
- [agent-development-lifecycle](/concepts/agent-development-lifecycle) 关注 Build → Test → Deploy → Monitor 的生命周期。
- [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) 关注不同 Agent 编排模式在成本、延迟、准确性和规模之间的取舍。
- [llm-summary-identification-step](/concepts/llm-summary-identification-step) 补充摘要/分析类输出在生成前应先判定 claim 是否被来源支持。
- [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk) 补充长程编辑中的内容保真失败模式：测试不仅要看最终任务是否成功，还要核验源文档在多步编辑中是否发生静默改写、遗漏或幻觉替换。
- [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) 将评测框架从质量测量延伸到行为晋升：用户纠正在通过离线回放、影子评测或等效门禁前，不应直接成为默认 Agent 行为。
- [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map) 将评测定位为 LLM 工程栈的最终控制层；本页保留面向检索、生成、工具行为、成本与延迟的生产级检查清单。
- [agent-research-evidence-gate](/concepts/agent-research-evidence-gate) 将该评测框架应用于研究型工作流：由 Judge 门禁在生成最终报告前先行裁决来源充分性与缺失信息。
- [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification) 收窄有状态计算机操作工作流的行为层：联合评估环境行为、任务深度与权威状态结果，并将模型、环境、任务和验证器失败解耦。
- [agent-harness-search-regularization](/concepts/agent-harness-search-regularization)（来源见 [rrsi-harness-search-regularization-2026-09](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/rrsi-harness-search-regularization-2026-09.md)）— RRSI 补充自我演化期间的候选准入视角：在冻结的评测条件下，同时观察未见任务迁移、基线方差和 token 成本；其来源特定门槛不成为本页的生产默认阈值。

## Relations

- refines: [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map), [agent-development-lifecycle](/concepts/agent-development-lifecycle)
- depends_on: [agent-self-validation-loops](/concepts/agent-self-validation-loops), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary)
- related: [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [agent-harness-search-regularization](/concepts/agent-harness-search-regularization), [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark), [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [llm-summary-identification-step](/concepts/llm-summary-identification-step), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation), [llm-context-engineering-layer](/concepts/llm-context-engineering-layer), [fixed-budget-optimizer-selection-aca-case](/concepts/fixed-budget-optimizer-selection-aca-case)

