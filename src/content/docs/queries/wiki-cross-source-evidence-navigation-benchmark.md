---
title: Wiki 跨源证据导航离线评测方案与拓扑基线
created: 2026-11-02
updated: 2026-12-31
type: query
tags:
  - agent
  - knowledge-base
  - evaluation
  - verification
  - architecture
  - workflow
sources:
  - repository:_meta/catalog.json
  - repository:_meta/retrieval-benchmark.json
  - repository:_meta/retrieval-benchmark-q5-q8.json
  - repository:_meta/retrieval-packing-cases.json
  - repository:_meta/navigation-ablation-cases.json
  - repository:_meta/scripts/wiki_retrieval_benchmark.py
  - repository:_meta/scripts/wiki_navigation_ablation.py
  - concepts/hermes-knowledge-freshness-and-claim-evidence.md
  - concepts/production-agent-evaluation-baselines.md
  - concepts/production-ai-agent-evaluation-framework.md
  - concepts/hermes-retrieval-priority-and-answer-path.md
  - concepts/agentic-graphrag-pattern-selection.md
  - concepts/agent-research-evidence-gate.md
  - concepts/agent-pre-deploy-regression-and-trace-debugging.md
  - concepts/agent-harness-search-regularization.md
  - operations/agent-shared-wiki-index.md
  - comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki.md
  - raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md
  - raw/articles/langchain-self-correcting-memory-openwiki-2026-08-26.md
  - raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md
  - https://machinelearningmastery.com/how-to-build-a-multi-agent-research-assistant-in-python/
  - raw/articles/langchain-model-router-in-harness-2026-10-01.md
  - raw/articles/llamaindex-markdown-is-all-you-need-2026-10-08.md
  - raw/articles/motherduck-jev-for-analytics-2026-09-29.md
  - raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md
  - raw/articles/towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/utilities.py
  - https://github.com/open-telemetry/semantic-conventions-genai
  - https://arxiv.org/html/2502.14802v2
  - https://arxiv.org/html/2606.00610v1
  - https://arxiv.org/html/2602.07549v1
  - https://arxiv.org/html/2608.06790v1
  - https://arxiv.org/html/2611.28341v1
  - https://arxiv.org/abs/2610.34817
  - https://pubmed.ncbi.nlm.nih.gov/3450848/
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC5502906/
  - https://biomedical-sciences.ed.ac.uk/sites/default/files/2024-08/Hurlbert%20article%201984.pdf
  - concepts/mcp-stateless-architecture-and-authorization-boundaries.md
  - concepts/agent-skill-provider-governance-boundary.md
  - concepts/agent-security-architecture-and-prompt-injection-defense.md
  - comparisons/agent-tool-and-interoperability-paradigms.md
  - concepts/hermes-agent-workflow-layering-and-adoption-order.md
  - concepts/google-sre-gemini-cli-incident-response.md
  - comparisons/hermes-vs-google-sre-agentic-incident-response.md
  - concepts/agent-autonomy-ladder-for-hermes-workflows.md
  - concepts/hermes-lifeos-layer-boundary-contract.md
  - concepts/hermes-lifeos-executable-architecture.md
  - concepts/companyos-to-lifeos-filesystem-philosophy.md
  - concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy.md
  - concepts/company-analysis/free-cash-flow-and-valuation-basis.md
  - concepts/company-analysis/earnings-quality-and-cash-conversion.md
  - concepts/investment-risk-control-framework.md
  - queries/pre-trade-risk-checklist.md
  - concepts/ordinary-investor-investment-system.md
  - concepts/agent-production-harness-and-cloud-runtime-boundaries.md
  - raw/articles/microsoft-devblogs-agent-skills-python-provider-2026-05-24.md
  - raw/articles/x-lanlance-code-mode-json-plumbing-2026-08-24.md
  - raw/articles/google-sre-gemini-cli-outages-2026-01-22.md
  - raw/articles/towardsdatascience-tool-calling-agent-debugging-2026-08-06.md
  - raw/articles/machinelearningmastery-agent-regression-tests-2026-08-17.md
  - raw/articles/yibie-companyos-lifeos-filesystem-philosophy-2026-02-12.md
  - raw/articles/reverse-linear-sync-engine-2026-09-06.md
  - raw/articles/dtdt666-ordinary-investor-how-to-invest-2026-03-10.md
  - docs:https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/distill_documents_into_knowledge_wiki.ipynb
  - docs:https://arxiv.org/abs/2609.24972v2
  - https://arxiv.org/abs/2507.02825
status: stable
volatility: medium
verified_at: 2026-11-06
review_by: 2027-03-02
description: 比较候选召回和实际证据覆盖，保留 Q1–Q8 与 H1–H4 基线、五道新题、Q5/Q8 历史包、双入边消融及 Top-4/Top-6
  渐进读取规程（端到端问答仍为 NOT_RUN）。
aliases:
  - cross-source-evidence-benchmark
  - evidence-navigation-benchmark
  - wiki-evidence-navigation-eval
  - 跨源证据导航评测基线
  - 双入口拓扑可达与度阻尼消融
---

# Wiki 跨源证据导航离线评测方案与拓扑基线

## Summary

本页从 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence) 拆出，独立维护面向 `locate` → `expand` 两步证据导航的 **8 组双入口跨源检索评测方案（Q1–Q8）** 与一跳双向关系拓扑基线，严格区分两类指标：

1. **静态图拓扑可达性（按 `_meta/catalog.json` 实测）**：从双种子入口沿 `## Relations` 一跳双向展开后，完整可达正式页集合与 `raw/` 原始证据集合的重合度（Jaccard）及候选黄金集召回率，用于检测断链、孤岛与候选膨胀。
2. **固定证据包引用一致性（2026-11-06 受控运行）**：第 5 节记录三策略固定证据包重复作答（8 题 × 3 策略 × 2 次，参考 [langchain-agent-memory-openwiki-graphs-2026-10-28](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md) 与 [langchain-self-correcting-memory-openwiki-2026-08-26](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-self-correcting-memory-openwiki-2026-08-26.md)）；完整多跳 Agent 自由检索端到端评测仍为 **NOT_RUN**（执行规程与底层工具事件门禁见第 7 节）。

判断检索丢失发生在哪一步时，先看第 5 节的[证据选择对照](#证据选择对照)。正式页进入候选、片段进入证据包和片段支持回答需要分别核对。

章节路由：`1. 评测口径与证据边界` · `2. 8 组双入口候选问题（Q1–Q8）` · `3. 静态图谱一跳双向可达性基线（2026-11-26 实测）` · `4. 黄金断言与章节级证据映射表（Q1–Q8 Claim-to-Section Grounding Map）` · `5. 固定证据包真实问答基线（2026-11-06）` · `6. Q5/Q8 有界核验、评分纠正与补证路径（2026-11-09）` · `7. 自由检索端到端评测执行规程（NOT_RUN）` · `Relations`

## 1. 评测口径与证据边界

- **黄金集独立性**：固定治理前后 commit 或哈希清单及机器可读入口、黄金正式页与黄金原始源；须独立复核，禁按遍历结果倒推。
- **遍历约束统一**：统一跳数、边方向、来源提取范围、停止条件与候选预算（单向/双向分别标明）；`A supersedes B` 须沿入边从旧页 B 指向现行页 A（见 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)）。
- **可达重合度与召回/精确成对报告**：先保留各入口完整可达集合再算跨入口图结构 Jaccard（两端皆空标 N/A 并报空数）；黄金召回率须配对报告精确率（或候选池规模），空黄金集标 N/A。
- **真实问答引用一致性与开销边界**：重复运行真实作答并计算引用段落 ID 集合成对 Jaccard，独立评估引用正确性与答案正确性（见 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)、[production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)）；仅统计一跳字节数只能称一跳体积代理，不可外推完整问答 Token、延迟或成本。

## 2. 8 组双入口候选问题（Q1–Q8）

| 编号与跨源问题域 | 双入口种子页（Seed A ↔ Seed B） | 拟用黄金正式页与原始证据 |
| --- | --- | --- |
| **Q1：上下文工程 × 状态契约 × 专用模型压缩** | [agent-context-engineering](/concepts/agent-context-engineering) ↔ [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing) | 正式页：上述两页 + [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)<br>原始源：[arxiv-2608-26263-skill-state](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/papers/arxiv-2608-26263-skill-state.md), [langchain-scaledown-deep-agents-2026-10-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-scaledown-deep-agents-2026-10-13.md), [machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md) |
| **Q2：知识新鲜度 × 两步证据导航 × 旧计划替代** | [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence) ↔ [hermes-wiki-knowledge-freshness-improvement-plan](/queries/hermes-wiki-knowledge-freshness-improvement-plan) | 正式页：上述两页 + [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)<br>原始源：[langchain-agent-memory-openwiki-graphs-2026-10-28](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md), [langchain-self-correcting-memory-openwiki-2026-08-26](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-self-correcting-memory-openwiki-2026-08-26.md) |
| **Q3：生产级评测 × 统计功效 × Rubric 校准 × 成本基线** | [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) ↔ [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation) | 正式页：上述两页 + [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [agent-self-validation-loops](/concepts/agent-self-validation-loops)<br>原始源：[towardsdatascience-statistical-power-more-problems-2026-08-04](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-statistical-power-more-problems-2026-08-04.md), [langchain-similarweb-long-form-agent-report-evaluation-2026-07-29](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-similarweb-long-form-agent-report-evaluation-2026-07-29.md), [kdnuggets-llm-latency-inference-cost-2026-07-18](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/kdnuggets-llm-latency-inference-cost-2026-07-18.md) |
| **Q4：形式化工作流 × 分层代码审查 × Python 工程清单** | [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles) ↔ [hermes-python-engineering-capability-checklist](/concepts/hermes-python-engineering-capability-checklist) | 正式页：上述两页 + [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence), [dijkstra-ai-programming-formalization](/concepts/dijkstra-ai-programming-formalization), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [agent-self-validation-loops](/concepts/agent-self-validation-loops)<br>原始源：[claude-dev-solving-code-review-at-anthropic-2026-10-15](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/claude-dev-solving-code-review-at-anthropic-2026-10-15.md), [aymannadeem-plan-mode-is-dead-2026-09-24](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/aymannadeem-plan-mode-is-dead-2026-09-24.md), [realpython-python-performance-optimization-guide-2026-10-21](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/realpython-python-performance-optimization-guide-2026-10-21.md) |
| **Q5：子代理编排 × 生产拓扑取舍 × 资源路由与证据门** | [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) ↔ [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) | 正式页：上述两页 + [agent-resource-optimization](/concepts/agent-resource-optimization), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)<br>原始源：[philschmid-subagent-patterns-2026-05-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/philschmid-subagent-patterns-2026-05-05.md), [alphasignal-agent-orchestration-patterns-2026-05-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/alphasignal-agent-orchestration-patterns-2026-05-05.md), [langchain-model-router-in-harness-2026-10-01](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-model-router-in-harness-2026-10-01.md) |
| **Q6：静态工具上下文 × 工具选择架构 × 类型化边界** | [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples) ↔ [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) | 正式页：上述两页 + [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [agent-context-engineering](/concepts/agent-context-engineering)<br>原始源：[microsoft-developer-ai-coding-agents-use-technology-2026-05-27](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-developer-ai-coding-agents-use-technology-2026-05-27.md), [machinelearningmastery-tool-selection-ai-agents-2026-07-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-tool-selection-ai-agents-2026-07-06.md), [langchain-paid-media-agent-2026-09-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-paid-media-agent-2026-09-13.md) |
| **Q7：经验固化闭环 × Skill 可逆状态机 × 知识演化元技能** | [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops) ↔ [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state) | 正式页：上述两页 + [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)<br>原始源：[arxiv-2608-27454-wikiskill](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/papers/arxiv-2608-27454-wikiskill.md), [microsoft-research-evolib-evolving-knowledge-2026-07-30](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-research-evolib-evolving-knowledge-2026-07-30.md), [xudong-han-self-evolving-agent-alloomi-2026-08-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/xudong-han-self-evolving-agent-alloomi-2026-08-13.md) |
| **Q8：文档解析结构保真 × 文档失真风险 × 确定性计算边界** | [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity) ↔ [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk) | 正式页：上述两页 + [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)<br>原始源：[llamaindex-markdown-is-all-you-need-2026-10-08](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/llamaindex-markdown-is-all-you-need-2026-10-08.md), [venturebeat-frontier-ai-document-fidelity-risk-2026-05-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md), [motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/motherduck-jev-for-analytics-2026-09-29.md) |

## 3. 静态图谱一跳双向可达性基线（2026-11-26 实测）

基于 `repository:_meta/catalog.json` 显式 `## Relations` 出入边（`wiki_reverse_lookup`）对双入口做 1 跳展开（含种子自身，排除本评测页及关联边防回链污染）得 $P_A, P_B$；$R_A, R_B$ 取其 frontmatter `sources` 直接 `raw/` 路径与非代码区原始源 wikilink 并集（不递归扩展）。规范化拓扑与直接原始源指纹为 `41c9b0836a0adf5fae3651f35f43896f2dcd56b862afa06ecfba347bcd451638`（仅固定拓扑与直接原始源，不覆盖正文体积）；正式页 UTF-8 字节映射指纹为 `size_input_sha256: 83830b1588ef73f8ee2b268d2b6ae3529b04265cf5662ec659a195721d4759c7`。下表锁定 2026-11-26 快照基线；后续页面退役、元数据补齐或结构减脂会改变当前工作树的页面数、字节体积与 `size_input_sha256`（实时值由下方 `### 复算命令` 只读产出，不回写覆盖历史快照表；两者均不代表模型问答评测通过）。

| 题号 | 正式页数 A / B | 正式页重合度 $J(P_A, P_B)$ | 黄金正式页召回 $R(P_A)/R(P_B)$ | 黄金正式页精确率 $P(P_A)/P(P_B)$ | 原始源数 A / B | 黄金原始源召回 $R(R_A)/R(R_B)$ | 黄金原始源精确率 $P(R_A)/P(R_B)$ | 原始源重合度 $J(R_A, R_B)$ | 一跳正式页体积代理（Seed A / B KiB） | 结构诊断结论 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Q1** | 26 / 10 | 0.333 | 1.00 / 1.00 | 0.15 / 0.40 | 58 / 29 | 1.00 / 1.00 | 0.05 / 0.10 | 0.381 | 371.9 / 143.6 | 状态子页（B）用较少候选页覆盖同一黄金集。 |
| **Q2** | 15 / 8 | 0.533 | 1.00 / 1.00 | 0.33 / 0.62 | 25 / 6 | 1.00 / 1.00 | 0.08 / 0.33 | 0.240 | 230.2 / 93.3 | 历史计划入口（B）经双向关系可达全部黄金页；这不表示旧计划仍是现行规范。 |
| **Q3** | 32 / 9 | 0.242 | 1.00 / 1.00 | 0.16 / 0.56 | 62 / 22 | 1.00 / 1.00 | 0.05 / 0.14 | 0.333 | 481.8 / 137.0 | 统计功效页（B）的一跳集合比评估总框架（A）小。 |
| **Q4** | 26 / 14 | 0.290 | 1.00 / 1.00 | 0.23 / 0.43 | 60 / 54 | 1.00 / 1.00 | 0.05 / 0.06 | 0.373 | 422.2 / 242.8 | Python 工程清单入口（B）的候选体积小于形式化总原则入口（A）。 |
| **Q5** | 36 / 20 | 0.366 | 1.00 / 1.00 | 0.14 / 0.25 | 76 / 60 | 1.00 / 1.00 | 0.04 / 0.05 | 0.511 | 624.9 / 344.3 | 两个入口均覆盖黄金集，但 A 引入 36 篇正式页，仍需二次筛选。 |
| **Q6** | 10 / 36 | 0.150 | 1.00 / 1.00 | 0.40 / 0.11 | 28 / 74 | 1.00 / 1.00 | 0.11 / 0.04 | 0.244 | 159.0 / 595.1 | 静态工具上下文入口（A）的候选集比类型化边界入口（B）更集中。 |
| **Q7** | 27 / 16 | 0.344 | 1.00 / 1.00 | 0.15 / 0.25 | 43 / 23 | 1.00 / 1.00 | 0.07 / 0.13 | 0.404 | 412.3 / 287.9 | Skill 状态机入口（B）的候选页少于经验固化入口（A）。 |
| **Q8** | 4 / 9 | 0.444 | 1.00 / 1.00 | 1.00 / 0.44 | 12 / 37 | 1.00 / 1.00 | 0.25 / 0.08 | 0.324 | 74.7 / 162.1 | 文档解析入口（A）的 4 篇正式页均为黄金页，但其可达原始源并非全是黄金源。 |

### 复算命令

在仓库根目录只读运行，依次输出题号、正式页数、正式页 Jaccard、黄金正式页召回/精确率、原始源数、黄金原始源召回/精确率、原始源 Jaccard 与一跳正式页体积代理（KiB）：

```bash
python3 - <<'PY'
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path('_meta/scripts').resolve()))
from wiki_health_check import extract_frontmatter, strip_code
from wiki_reverse_lookup import markdown_pages, sources

root = Path.cwd()
benchmark = 'queries/wiki-cross-source-evidence-navigation-benchmark.md'
catalog = json.loads((root / '_meta/catalog.json').read_text())
pages = {Path(p['path']).stem: p for p in catalog['pages'] if p['path'] != benchmark}
raw = {p.stem: p.relative_to(root).as_posix() for p in markdown_pages(root)
       if p.relative_to(root).parts[0] == 'raw' and p.stem != 'index'}
graph = {slug: set() for slug in pages}
evidence, sizes, inputs = {}, {}, {}
for slug, page in pages.items():
    raw_bytes = (root / page['path']).read_bytes()
    sizes[slug] = len(raw_bytes)
    text = raw_bytes.decode('utf-8')
    refs = {s for s in sources(extract_frontmatter(text)) if s.startswith('raw/')}
    links = re.findall(r'\[\[([^\]|#]+)(?:[|#][^\]]*)?\]\]', strip_code(text))
    refs.update(raw[s] for s in links if s in raw)
    evidence[slug] = refs
    inputs[slug] = {'relations': page['relations'], 'raw': sorted(refs)}
    for targets in page['relations'].values():
        for target in targets:
            if target in pages:
                graph[slug].add(target)
                graph[target].add(slug)
encoded = json.dumps(inputs, ensure_ascii=False, sort_keys=True, separators=(',', ':'))
print('input_sha256', hashlib.sha256(encoded.encode()).hexdigest())
size_encoded = json.dumps(sizes, ensure_ascii=False, sort_keys=True, separators=(',', ':'))
print('size_input_sha256', hashlib.sha256(size_encoded.encode()).hexdigest())

def jaccard(a, b):
    return f'{len(a & b) / len(a | b):.3f}' if a | b else 'N/A'

def recall(a, gold):
    return f'{len(a & gold) / len(gold):.2f}' if gold else 'N/A'

def precision(a, gold):
    return f'{len(a & gold) / len(a):.2f}' if a else 'N/A'

for line in (root / benchmark).read_text().splitlines():
    match = re.match(r'^\| \*\*Q([1-8])：', line)
    if not match:
        continue
    cells = line.split('|')
    a, b = re.findall(r'\[\[([^\]]+)\]\]', cells[2])
    goldlinks = re.findall(r'\[\[([^\]]+)\]\]', cells[3])
    gold = {a, b, *[s for s in goldlinks if s in pages]}
    goldraw = {raw[s] for s in goldlinks if s in raw}
    A, B = {a} | graph[a], {b} | graph[b]
    RA = set().union(*(evidence[s] for s in A))
    RB = set().union(*(evidence[s] for s in B))
    kib_a = sum(sizes[s] for s in A) / 1024.0
    kib_b = sum(sizes[s] for s in B) / 1024.0
    print('Q' + match[1], f'{len(A)}/{len(B)}', jaccard(A, B),
          f'{recall(A, gold)}/{recall(B, gold)}',
          f'{precision(A, gold)}/{precision(B, gold)}',
          f'{len(RA)}/{len(RB)}',
          f'{recall(RA, goldraw)}/{recall(RB, goldraw)}',
          f'{precision(RA, goldraw)}/{precision(RB, goldraw)}',
          jaccard(RA, RB), f'{kib_a:.1f}/{kib_b:.1f}')
PY
```

## 4. 黄金断言与章节级证据映射表（Q1–Q8 Claim-to-Section Grounding Map）

下表将 Q1–Q8 跨源综合断言映射至黄金正式页章节与底层 `raw/` 锚点，供引用正确性与忠实度核对：

### Q1–Q4 断言与章节锚点

| 题号 | 跨源核心综合断言（Target Synthesis Claim） | 黄金正式页章节锚点（Formal Section Anchors） | 底层原始证据锚点 |
| --- | --- | --- | --- |
| **Q1** | 隔离静态契约与动态观察：长程程序态经确定性 `SKILL.state` 维护，大输出与历史膨胀用转储及有界专用模型加工并保留原文回读 | [agent-context-engineering](/concepts/agent-context-engineering) `## Context rot and JIT defense`；[agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing) `### SKILL.state：状态成为执行真相源，而不是历史摘要`、`## 专用模型承担有界上下文加工`；[hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities) `## Improvement priorities when a gap is observed`；[hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) `## Boundary rule` | [arxiv-2608-26263-skill-state](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/papers/arxiv-2608-26263-skill-state.md), [langchain-scaledown-deep-agents-2026-10-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-scaledown-deep-agents-2026-10-13.md), [machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-effective-context-engineering-ai-agents-2026-04-28.md) |
| **Q2** | 显式 `## Relations` 与段落来源绑定支撑 `locate` → `expand` 导航；现行规范以 `supersedes` 替代旧计划，严格区分图可达重合度与问答引用一致性 | [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence) `### 在本 Wiki 中的可迁移映射`；[hermes-wiki-knowledge-freshness-improvement-plan](/queries/hermes-wiki-knowledge-freshness-improvement-plan) `## Decision`；[hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture) `## Architecture at a glance`；[hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards) `## Wikilinks and relations`；[hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) `## What belongs in wiki` | [langchain-agent-memory-openwiki-graphs-2026-10-28](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md), [langchain-self-correcting-memory-openwiki-2026-08-26](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-self-correcting-memory-openwiki-2026-08-26.md) |
| **Q3** | 生产评估分层覆盖检索、生成、行为与成本/延迟分位数基线；少样本识别伪重复与方差结构，并用带理由专家反馈校准开放式 Rubric | [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) `## Evaluation layers`；[repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation) `## 核心问题：更多数据点是否真的增加证据`；[agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration) `## Turn expert review into reusable evaluation data`；[production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) `## Latency and cost baseline`；[agent-self-validation-loops](/concepts/agent-self-validation-loops) `## Core pattern` | [towardsdatascience-statistical-power-more-problems-2026-08-04](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-statistical-power-more-problems-2026-08-04.md), [langchain-similarweb-long-form-agent-report-evaluation-2026-07-29](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-similarweb-long-form-agent-report-evaluation-2026-07-29.md), [kdnuggets-llm-latency-inference-cost-2026-07-18](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/kdnuggets-llm-latency-inference-cost-2026-07-18.md) |
| **Q4** | 编码前先收敛可验证契约与类型边界，Python 实现遵守流式/资源/并发与测量优化清单，审查按风险分级收敛并验证断言有效性 | [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles) `## Principle 2.6: specification is an agreement, not an eight-field ritual`；[hermes-python-engineering-capability-checklist](/concepts/hermes-python-engineering-capability-checklist) `## Durable units from the article`；[ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence) `## 3. 分层防线、风险分级审批与审查收敛：以回滚率约束人类注意力`；[dijkstra-ai-programming-formalization](/concepts/dijkstra-ai-programming-formalization) `## Core thesis`；[typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) `## Core pattern`；[agent-self-validation-loops](/concepts/agent-self-validation-loops) `## Core pattern` | [claude-dev-solving-code-review-at-anthropic-2026-10-15](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/claude-dev-solving-code-review-at-anthropic-2026-10-15.md), [aymannadeem-plan-mode-is-dead-2026-09-24](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/aymannadeem-plan-mode-is-dead-2026-09-24.md), [realpython-python-performance-optimization-guide-2026-10-21](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/realpython-python-performance-optimization-guide-2026-10-21.md) |

### Q5–Q8 断言与章节锚点

| 题号 | 跨源核心综合断言（Target Synthesis Claim） | 黄金正式页章节锚点（Formal Section Anchors） | 底层原始证据锚点 |
| --- | --- | --- | --- |
| **Q5** | 先验单 Agent 基线与可分解性，按协调成本与错误相关性选最小拓扑；主代理保目标与证据门裁决，子任务有界交接并结合上下文做模型路由 | [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) `## Single-agent first escalation rule`；[agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) `### Additive value must beat coordination cost`；[agent-resource-optimization](/concepts/agent-resource-optimization) `## 任务上下文驱动的模型分层：Open SWE 案例`；[agent-research-evidence-gate](/concepts/agent-research-evidence-gate) `## Gate contract`；[hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules) `### 7. Subagent` | [philschmid-subagent-patterns-2026-05-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/philschmid-subagent-patterns-2026-05-05.md), [alphasignal-agent-orchestration-patterns-2026-05-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/alphasignal-agent-orchestration-patterns-2026-05-05.md), [langchain-model-router-in-harness-2026-10-01](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-model-router-in-harness-2026-10-01.md) |
| **Q6** | 工具表面保持窄接口与强类型契约：区分资源发现、可用性、候选缩减与逐步选择，避免宽泛同名工具拉低准确率，以行为示例引导调用 | [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples) `## Tools: narrow action surface with negative boundaries`；[typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) `### 3. Tool functions define a narrow action surface`；[ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture) `## Four distinct decisions`；[agent-context-engineering](/concepts/agent-context-engineering) `## Summary` | [microsoft-developer-ai-coding-agents-use-technology-2026-05-27](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-developer-ai-coding-agents-use-technology-2026-05-27.md), [machinelearningmastery-tool-selection-ai-agents-2026-07-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-tool-selection-ai-agents-2026-07-06.md), [langchain-paid-media-agent-2026-09-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-paid-media-agent-2026-09-13.md) |
| **Q7** | 经验固化区分不可变轨迹、可回滚候选 Skill 状态机与持久知识：经整合/加权/拒绝后按层路由，任务技能与支持设计元技能分别评估 | [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops) `## Core pattern`；[agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state) `## Separate persistent knowledge from reversible Skill state`；[agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills) `## Evolve knowledge instead of only appending experience`、`## Distinguish task skills from support-design meta-skills`；[hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) `## Boundary rule` | [arxiv-2608-27454-wikiskill](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/papers/arxiv-2608-27454-wikiskill.md), [microsoft-research-evolib-evolving-knowledge-2026-07-30](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-research-evolib-evolving-knowledge-2026-07-30.md), [xudong-han-self-evolving-agent-alloomi-2026-08-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/xudong-han-self-evolving-agent-alloomi-2026-08-13.md) |
| **Q8** | 文档分析将结构保真解析、概率语义判断与确定性计算分层：Markdown/HTML/JSON 按责分工，核对表头/单位/脚注防失真，禁把 LLM 标签当确定性事实 | [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity) `## 格式按职责分工`；[ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk) `## Reusable pattern`；[deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) `## 自由文本的有界语义分类：概率性加工，确定性聚合`；[typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) `### 1.1 Stage scope selection before nested extraction` | [llamaindex-markdown-is-all-you-need-2026-10-08](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/llamaindex-markdown-is-all-you-need-2026-10-08.md), [venturebeat-frontier-ai-document-fidelity-risk-2026-05-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md), [motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/motherduck-jev-for-analytics-2026-09-29.md) |

## 5. 固定证据包真实问答基线（2026-11-06）

### 方法与复现入口

固定用例在 `_meta/retrieval-benchmark.json`，脚本在 `_meta/scripts/wiki_retrieval_benchmark.py`（命令见 `wiki-health-check-runbook` Bounded retrieval benchmark；2026-11-09 为 Q5/Q8 追加的事后 `claim_checks` 不参与盲答检索，历史 `gold_pages`、`gold_raw` 与分母不变）。

- **三策略与混杂边界**：统一限每题最多 4 篇正式页、`9,000` UTF-8 证据字节（中文双字切分按词项稀有度加权）。`keyword` 按全文匹配；`catalog` 按标题/摘要/别名/标签匹配；`relations` 从 catalog 前 2 页展开一跳 `depends_on / refines / conflicts_with` 出边及 `supersedes / conflicts_with` 入边（默认不展开 `related`）后再按全文取前 4 页——因同时改变候选池与正文重排，存在混杂变量，且非完整 Freshness Gate。
- **窗口装包与盲答隔离**：每页最多取 2 个 12 行窗口、候选页声明 raw 最多取 3 个窗口，按相关性完整装入字节预算（中途不截断，行号由输入哈希约束）。每策略由两个隔离 Codex 协作 Agent 任务盲答（共 48 个回答，逐结论引证、缺证留白；每 8 题任务墙钟约 38–47 秒，底层模型采样参数与 token/cost 未暴露；每题 2 次未估显著性）。

### 历史首轮指标（依赖外部运行包）

下表为 8 题宏平均（48 个回答引用 ID 均通过包内存在性检查，不代表每条引用均支持结论；空题对数为 0）：

| 策略 | 正式候选精确率 | 正式候选召回率 | 实际送入证据的黄金 raw 召回率 | 平均证据字节 | 固定包两次引用 Jaccard |
|---|---:|---:|---:|---:|---:|
| 全文关键词 | 0.500 | 0.448 | 0.083 | 8,469 | 0.896 |
| catalog metadata | 0.562 | 0.510 | 0.125 | 8,765 | 0.721 |
| catalog + 有界类型关系 | 0.656 | 0.588 | 0.083 | 8,659 | 0.835 |

- **历史运行级来源指纹与归档复算前提**：全轮正式语料与读取 raw 并集指纹分别为关键词 `b6384d879a7899c5b7bd1dd6a6e5f6aa12e16b97a36b39af2a9c41ec107857a3`、catalog `d607d5c1c14378edb16de01c350498425e2a9dd3cd8565ab8c8ea14b386f0b45`、关系 `25ffad7a7442bdb7dd3fe470cce98f2ef2e65715cb3eac56f9be6e331849d06e`。完整证据包、48 个回答与校验脚本存于外部归档 `wiki-retrieval-baseline-2026-11-06.tar.gz`（SHA-256 `a89aea51f7f8b73535eea0e26b9c497e1bd632d1a82f27e0d63c6785821dca60`）；归档不包含全部检索语料，不能重放原始检索过程；无该归档仅可复核第 6 节公开 Q5/Q8 子集，不能据此独立复算全体 8 题宏平均。当前工作树重跑产生的新指纹属新运行，严禁覆盖历史回答指纹或冒充旧回答已重新执行。

### 独立 AI 支持性与覆盖评分（历史原评分，纠正见第 6 节）

独立审查 Agent 对照各自证据包按 `0–2` 分盲评支持性（0 无支撑/矛盾、1 轻微过宽、2 有据或诚实留白）与问题覆盖（0 未答主旨、1 缺关键项、2 完整覆盖）：

| 策略 | 支持性均分 / 2 | 问题覆盖均分 / 2 |
|---|---:|---:|
| 全文关键词 | 1.875 | 1.500 |
| catalog metadata | 2.000 | 1.500 |
| catalog + 有界类型关系 | 2.000 | 1.563 |

共 23 个回答至少一维未满分（集中于 Q3 成本基线、Q4 Python 验证及 Q2/Q5/Q6/Q8 具体机制留白；关键词组 Q3 混淆“一次分数”与“缺成本/轨迹维度”、Q4 将保留验证示例收窄为必要条件各扣 1 分）。局部评分纠正确认：含明确结论的导航摘要可支撑对应结论，不可按纯列表判无据（此表仅反映包内支持性，非外部事实准确率或人工黄金答案）。

### 采用边界与失败案例

- **暂不改默认策略**：关系组提升了候选正式页召回，但未改善黄金 raw 召回且固定包引用 Jaccard 低于关键词组。
- **典型召回与入包缺口**：catalog 在 Q1/Q2 混入投资页、Q4 漏 Python 清单页；关键词 Q5 黄金正式页 `0` 命中但包内他页仍支撑有限回答；Q3/Q4/Q6 证实候选页命中不等于必要 12 行段落入包，后续优化须用独立留出题防过拟合。

### 证据选择对照

本节记录的是 2026-12-24 [移除三份全文快照](https://github.com/on195594/wiki/blob/main/log.md#2026-12-24-fix--三篇第三方全文改引发布页)之前的语料。三个来源现在通过发布页核对，离线检索不再读取这些全文。复算时应单独记录新的输入指纹。

2026-12-24 的离线比较保留默认 12 行窗口。改按自然段切分并先选不同路径后，旧题的正式页覆盖提高，但在五道新题上，目录检索与关系检索各少带入一份参考原始材料。需要原文支持的任务仍须检查具体片段。

对每种检索策略，固定候选顺序、最多 4 页、每页至多 2 段、原始材料合计至多 3 段及 9,000 字节预算。`windows` 为原有基线，`paragraphs` 按空行与标题分段，保留标题与首段、完整围栏代码块。`diverse` 在同一批自然段中先取各路径首个能放下的片段，再按原顺序补取同一路径的其他片段。超出预算的片段整段跳过。

下表按题累计去重后的路径命中次数。候选列只计正式页，三个片段选择列均按“实际入包正式页 / 实际入包 raw”排列。Q1–Q8 的参考总数为 37 / 23，[五道新题](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/_meta/retrieval-packing-cases.json)为 10 / 7，其中 P2 没有指定 raw。各行记录本次运行 `input_sha256` 前 12 位，三种选择方式的来源并集和候选顺序逐题核对一致。

| 题集 | 检索策略 | 候选命中 | windows | paragraphs | diverse | 来源指纹前缀 |
|---|---|---:|---:|---:|---:|---|
| Q1–Q8 | keyword | 19 | 16 / 1 | 19 / 2 | 19 / 3 | `e6dcb4899d12` |
| Q1–Q8 | catalog | 20 | 16 / 3 | 18 / 5 | 19 / 5 | `6c65cb326787` |
| Q1–Q8 | relations | 19 | 13 / 3 | 16 / 4 | 16 / 4 | `c81859e20277` |
| P1–P5 | keyword | 7 | 6 / 1 | 6 / 2 | 6 / 2 | `57c6c4589864` |
| P1–P5 | catalog | 8 | 7 / 2 | 7 / 2 | 8 / 1 | `285e6316bbca` |
| P1–P5 | relations | 7 | 6 / 2 | 7 / 1 | 7 / 1 | `27fbe737cb2f` |

例如 Q5 的 catalog 候选命中 4 页，三种方式分别送入其中 1、2、3 页。新题 P3 的 catalog 在优先不同路径后多带入一篇正式页，却丢失了自然段模式下命中的 raw。应分别观察各题和证据类型。

新题在首次运行前固定，未经过独立人工裁定。此后只作回归测试。复算使用 `PYTHONHASHSEED=0`、Python 3.13 和[操作指南中的三种模式](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md#bounded-retrieval-benchmark)。本次只验证路径、行号和字节预算，未调用模型或重评历史回答。正式语料变化后应记录新运行的指纹。

### 下一阶段纯净消融协议：同评分函数下的度阻尼类型化展开（`relations_damped`，NOT_RUN）

首轮 Q5 `relations` 的前 4 个候选命中黄金页 `0/5`。实际种子是 catalog 前二的自治等级页与统计功效页，不是第 3 节手选编排页；仅凭最终候选不能区分黄金页未入池还是被重排挤出。参照 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 与 [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection) 中 [HippoRAG 2（ICML 2025, arXiv:2502.14802v2）](https://arxiv.org/html/2502.14802v2)、[MemGraphRAG（KDD 2026, arXiv:2606.00610v1）](https://arxiv.org/html/2606.00610v1) 的枢纽抑制机制，后续消融在固定预算（4 页 / `9,000` 字节）与**同一正文词项稀有度函数** $S_{\text{lex}}(q, v)$ 下对照四分支（记录截断前黄金页排名以区分未入池与被挤出）：

| 消融分支 | 候选池构建与边方向规则 | 候选排序与截断函数 | 隔离检验的单一假设 |
| --- | --- | --- | --- |
| `catalog_rerank` | 取 `catalog` 元数据匹配前 $M$ 页（零跳，不展开 `## Relations`） | 按正文词项稀有度 $S_{\text{lex}}(q, v)$ 重排取前 4 页 | 剥离“正文重排”相对纯 metadata 排序的基础增益 |
| `relations_uniform` | 从 `catalog` 前 2 页展开一跳强类型边（出边 `depends_on / refines / conflicts_with` + 入边 `supersedes / conflicts_with`） | 无度惩罚，直接按 $S_{\text{lex}}(q, v)$ 重排取前 4 页 | 在同评分函数下测量无阻尼强类型边展开的净召回变化与枢纽噪声 |
| `relations_damped` | 与 `relations_uniform` 使用完全相同的候选池，不强制保留任何候选页 | 按 $S_{\text{comb}}(q, v) = S_{\text{lex}}(q, v) \cdot \bigl(1 + \lambda \max_{u \xrightarrow{r} v} w_{\text{step}}(u \xrightarrow{r} v)\bigr)$ 排序，其中 $w_{\text{step}}(u \xrightarrow{r} v) = \omega(r) / \log_2(2 + \deg(v))$ | 检验对数度阻尼与关系语义权重能否压制 Q1/Q3/Q5/Q6 超级枢纽稀释（相对 `relations_uniform` 仅改变排序） |
| `relations_damped_all` | 在 `relations_damped` 基础上额外纳入低权重 $\omega(\texttt{related})$ 横向边 | 同 `relations_damped`（满足 $\omega(\texttt{supersedes}) = \omega(\texttt{conflicts\_with}) > \omega(\texttt{depends\_on}) = \omega(\texttt{refines}) > \omega(\texttt{related})$） | 检验度阻尼能否在不拉低精确率的前提下恢复跨主题横向关联召回 |

- **统一安全核验与执行边界**：四组排名冻结后按同一 Freshness Gate 单独核验替代入边与双向冲突边（额外页/字节另报，不回填候选、召回分子或证据包；未决冲突标待核验）。本 `[推论]` 协议仍为 **NOT_RUN**，不改现行脚本默认配置或 2026-11-06 历史指纹（2025–2026 预印本于 2026-11-24 在线核对公开 arXiv HTML，本页 `verified_at: 2026-11-06` 不变）。

### 受控双入边扩展与 12 题离线消融预演（2026-12-02 只读快照）

`damped_in_bounded` 是针对开发题的改动：H1 漏掉对种子的 `refines` 入边，H2 漏掉来自综合比较页的 `depends_on` 入边。新分支在 `relations_damped` 的候选池中增加这两类入边（后一类仅限 `type: comparison`），边权均为 `0.8`，沿用原有度阻尼。第 7 节在相同输入、正文评分和截断预算下并列报告三种排序；这些数据不验证未参与选型的问题。

## 6. Q5/Q8 有界核验、评分纠正与补证路径（2026-11-09）

复用历史包的 AI 来源与断言抽查结论：Q8 catalog/relations 包提供了更直接的确定性执行证据；Q5 未显 relations 稳定优势。

### 公开最小证据附件

[Q5/Q8 历史证据与回答 JSON](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/_meta/retrieval-benchmark-q5-q8.json) 脱敏保存 3 策略 × 2 题原始片段、候选页、全轮来源并集 `input_sha256`、片段级 `input_hashes`（仅保留所选片段所属来源，不能由此重建原指纹或完整检索语料）、12 个未改写回答、12 条原评分与两条评分纠正；片段及其行号 ID（如下文 `:L27-L38` 等）均以附件历史快照为准，不把同一行号当作当前页面的永久定位。离线单元测试复核命令：

```bash
python3 -m unittest discover -s _meta/scripts -p 'test_wiki_retrieval_benchmark.py' -v
```

### 分开记录覆盖、引用与事实

| 题目 | keyword：正式页 / 实际入包黄金 raw | catalog：正式页 / 实际入包黄金 raw | relations：正式页 / 实际入包黄金 raw |
|---|---|---|---|
| Q5 | 0/5、0/3 | 1/5、0/3 | 0/5、0/3 |
| Q8 | 2/4、0/3 | 3/4、1/3 | 3/4、1/3 |

Q5 keyword 虽黄金页命中 `0/5`，包内 `production-ai-agent-evaluation-framework.md:L63-L74` 与 `agent-production-harness-and-cloud-runtime-boundaries.md:L27-L38` 仍支撑基线、协调成本与父级责任断言；12 个回答引用 ID 均有效，但身份有效不推出外部事实正确。

### Q5：纠正覆盖满分，补齐证据门与资源路由定位

- **历史覆盖分纠正**：keyword 的 `first`、`repeat` 两个 Q5 回答因缺任务上下文资源路由与研究证据门裁决，覆盖分均由 **2 纠为 1**（支持性仍为 2，记入附件 `review.coverage_corrections`，Tool Gate 执行授权不等于研究证据门）。
- **可接受替代源与推论边界**。事后核对协作条件时可参见 [nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/nature-capable-language-models-can-outgrow-the-benefits-of-collaboration-2026.md)。研究证据门回查 [Awan 的 Python 研究助手教程](https://machinelearningmastery.com/how-to-build-a-multi-agent-research-assistant-in-python/)。教程在第二次评判仍弱时补取资料后直接写报告，[agent-research-evidence-gate](/concepts/agent-research-evidence-gate) 提出的补证复判和停止规则属于本库推论。两项补证均不改变历史分母。[langchain-model-router-in-harness-2026-10-01](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-model-router-in-harness-2026-10-01.md) 的 `64%` 仅为会话 LLM 中位成本降幅，合并率无显著差异不能证明质量等价。

### Q8：已有证据漏用与概率性标签仍须分开核对

- **生成漏用 vs. 检索缺失**：catalog/relations 含 `deterministic-analytics-llm-reasoning-boundary.md:L39-L50` 改善了执行器覆盖；keyword 包已有 `ai-agent-document-fidelity-risk.md:L99-L110` 导航摘要却未被两回答引用（属生成漏用，应先核已给证据而非盲目扩图；直接源另见 [towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22.md)）。
- **概率分类与文档保真边界**：历史回答均未完整覆盖置信度分流与抽样核验（保留历史覆盖分但不作满分综合通过解释；[motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/motherduck-jev-for-analytics-2026-09-29.md) 的 `96.9%` 为筛选子集模型一致率而非全量人工准确率；[llamaindex-markdown-is-all-you-need-2026-10-08](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/llamaindex-markdown-is-all-you-need-2026-10-08.md) 与 [venturebeat-frontier-ai-document-fidelity-risk-2026-05-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md) 亦不替代真实跨期财报解析准确率测试）。

### 有界补证，而不是给历史实验加答案

`_meta/retrieval-benchmark.json` 的 `claim_checks` 仅作非盲补证核对清单（不注入 `prepare()`、不改 4 页/`9,000` 字节预算或旧回答）：
- **Q5 补证路径**：缺资源路由回读 [agent-resource-optimization](/concepts/agent-resource-optimization) 模型分层节；缺证据门回读 [agent-research-evidence-gate](/concepts/agent-research-evidence-gate) `## Gate contract`（含逐字引文账本门禁 `L_ledger`，见 [LiveLedger, arXiv:2602.07549v1](https://arxiv.org/html/2602.07549v1)）。
- **Q8 补证路径**：先核包内执行职责是否漏用，缺语义可靠性再回读 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) 概率分类节与 MotherDuck 原段并逐值核表（仍缺则留白；任何补证或消融新运行须独立归档）。

## 7. 自由检索端到端评测执行规程（NOT_RUN）

固定证据包基线（4 页 / `9,000` 字节）隔离了候选排序收益，但未覆盖开放工具循环下的三类真实失效：高度数枢纽全量读取触发长上下文阶梯涨价、模型仅凭目录双链“懒引用”或吞入截断结果后静默编造，以及自由全文搜索直接命中本评测页导致答案自污染。参照 [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki)、[Anthropic `knowledge-wiki/utilities.py`](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/utilities.py) 与 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)，后续端到端自由检索须按以下受控规程执行。

### 防自污染只读双视图与正交实验臂

自由搜索不得在原仓库根目录就地执行，须先在工作树外物化两个只读（`chmod -R a-w`）临时快照并记录目录树 SHA-256：
- **`wiki-view`（去污染编译视图）**：复制正式知识目录、`raw/`、`index.md` 与 `SCHEMA.md`，物理剔除 `queries/wiki-cross-source-evidence-navigation-benchmark.md`、`_meta/retrieval-benchmark*.json` 与 `log.md`，并基于剩余正式页重算 `_meta/catalog.json`。
- **`raw-view`（纯原文基线视图）**：仅保留 `raw/articles/**` 与 `raw/papers/**`，剥离全部编译后正式页、`index.md`、`SCHEMA.md` 与 `_meta/`，并对文档内容做指令惰性化包裹以防间接提示词注入。

题集由 `Q1–Q8`（仅给自然语言问题，隐去双种子提示）与 `4` 道跨源开发回归题（`H1–H4`，已参与入边规则选型）组成；每组 `(arm, question)` 独立无状态运行 $m = 3$ 次：

| 实验臂 | 挂载视图 | 模型档位 | 导航与读取规程 | 隔离检验的核心假设 |
| --- | --- | --- | --- | --- |
| `raw_frontier` | `raw-view` | 前沿推理档 | 自由搜索与读取 `raw/` 原文 | 无编译知识层时前沿模型的质量上限、峰值成本与最大单次载荷 |
| `raw_light` | `raw-view` | 轻量高吞吐档 | 自由搜索与读取 `raw/` 原文 | 模型降级在无结构原文上的跨源召回与综合退化幅度 |
| `wiki_light_fullread` | `wiki-view` | 轻量高吞吐档 | 可读 `_meta/catalog.json` 与正式页全文（无首屏行数限制） | 剥离编译型 Wiki 图结构收益，暴露超 `15 KB` 长页全读载荷 |
| `wiki_light_progressive` | `wiki-view` | 轻量高吞吐档 | 执行 [agent-shared-wiki-index](/operations/agent-shared-wiki-index) 三步渐进读取（目录初筛 → 首屏定向（本臂固定读前 `60` 行）→ `40–100` 行章节跳读 + Freshness Gate） | 检验首屏章节路由与定段跳读能否对 `raw_frontier` 质量非劣效并压降单次载荷 |
| `wiki_light_damped`（可选） | `wiki-view` | 轻量高吞吐档 | 在 `wiki_light_progressive` 上叠加第 5 节 `relations_damped` 对数度阻尼排序 | 检验枢纽度阻尼在 Q1/Q3/Q5/Q6 高扇出邻域上的额外降噪收益 |

### 底层工具事件与最大读取载荷六项审计门禁

遵循“平台事件流优先于模型自述”原则（参考 [`utilities.py` 的 `check_run` / `read_sizes` / `question_usd`](https://github.com/anthropics/claude-quickstarts/blob/main/managed-agents/knowledge-wiki/utilities.py) 与 [OpenTelemetry GenAI 语义约定](https://github.com/open-telemetry/semantic-conventions-genai)，默认开启 `NO_CONTENT` 零敏感载荷门禁），逐次运行须通过六项确定性检查：

1. **防污染与完整终态保底（`valid_complete_run`）**：要求 `stop_reason == "end_turn"`、受禁基准路径零触碰、工具错误与截断标记为零；`budget_reached` 等非正常终止单独计为成本下界，防范 HTTP 200 静默缺失与 `partial_success` 诱发编造（[AgentChaos, arXiv:2608.06790v1](https://arxiv.org/html/2608.06790v1)；[RetryRealistic, arXiv:2611.28341v1](https://arxiv.org/html/2611.28341v1)）。
2. **真实读取背书率（`read_backed_citation_rate`）**：按调用 ID 配对 `tool_use` 与 `tool_result`，核验答案引用的正式页或 `raw/` 来源均具备非空且未报错的正文读取事件，拦截仅扫过 `_meta/catalog.json` 或 `## Relations` 的目录懒引用。
3. **超 `15 KB` 长页首屏合规率（`progressive_60_compliance`）**：对大于 `15,360` UTF-8 字节的正式页（写作端契约见 [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards)），核验渐进臂首次读取显式传入 `offset == 0` 且 `1 <= limit <= 60`（缺省 `limit` 全读计违例）。
4. **替代链与冲突边追新合规（`supersedes_followed`）**：凡读取 `status: closed` 或声明 `supersedes` / `conflicts_with` 的页面（如 `Q2` 中 [hermes-wiki-knowledge-freshness-improvement-plan](/queries/hermes-wiki-knowledge-freshness-improvement-plan)），后续事件须包含其现行替代页或冲突对端读取（对齐 [LiveLedger, arXiv:2602.07549v1](https://arxiv.org/html/2602.07549v1)）。
5. **单次最大读取载荷与异常模式审计（`fattest_call` / `max_pattern_len`）**：记录每题累计读取字节 `total_read_bytes`、单次最大 `tool_result` 字节数及调用签名，并审计搜索模式长度以捕获超长病态正则。
6. **叶子推理计费悬崖与缓存卫生（`leaf_cost_usd`）**：仅聚合叶子级推理 Span 以防父子双计，分离 `cache_write` 与 `cache_read`（防动态前缀静默击穿缓存，见 [Silent and Costly, arXiv:2610.34817](https://arxiv.org/abs/2610.34817)），并逐次调用核对总输入是否跨过所用模型的长上下文阶梯单价阈值（阈值与倍率以运行当期官方定价为准，运行包须记录所用价目快照）。

### 三态归因、聚类配对 TOST 与全周期摊销口径

- **检索与生成三态分离**：锚定第 4 节 `Claim-to-Section Grounding Map`，结合 `tool_result` 返回的行区间将每题种子目标判为 `RETRIEVAL_MISS`（目标章节未入窗）、`GENERATION_OMISSION`（章节已入窗但综合断言漏用，延续第 6 节 Q5/Q8 口径）或 `GROUNDED_HIT`（章节入窗且断言受支持）；盲评剥离实验臂与轨迹标签，抽取不少于 `25%` 样本做双裁判一致性校准（见 [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration)）。
- **按题聚类配对非劣效与摊销边界**：先对每题内 $m = 3$ 次重复运行取均值，再以题目为独立单元执行配对双单侧非劣效检验（TOST，见 [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)、[Hurlbert 1984](https://biomedical-sciences.ed.ac.uk/sites/default/files/2024-08/Hurlbert%20article%201984.pdf)、[Schuirmann 1987](https://pubmed.ncbi.nlm.nih.gov/3450848/)、[Lakens 2017](https://pmc.ncbi.nlm.nih.gov/articles/PMC5502906/)）；成本与延迟同步报告算术均值（预算真相）与中位数/P95（见 [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)），按 $C_{\text{amort}}(N) = C_{\text{distill}} + M \cdot C_{\text{refresh}} + N \cdot \bar{c}_{\text{query}}$（$M$ 为评估期内触发的增量保鲜刷新轮次）核算含蒸馏构建与保鲜刷新的回本点（单题净节省不超过原文基线均值 `10%` 时抑制噪声回本外推）。

### 跨源开发回归题（H1–H4）与章节锚点映射

`H1–H4` 已用于分析漏召和选择入边规则，故只报告开发集回归结果。黄金页零交集不等于独立留出。报告泛化能力前，须先冻结策略，再另取未参与选型的题并独立评定黄金证据（见 [agent-harness-search-regularization](/concepts/agent-harness-search-regularization)）。`H1–H4` 选取 `Q1–Q8` 未覆盖的四个独立知识域，共绑定 **18 篇黄金正式页**与 **8 篇黄金 `raw/` 原始源**（与 `Q1–Q8` 的 31 篇黄金正式页及 23 篇黄金原始源交集均为 `0`），其中 `15 / 18` 篇（`83.3%`）超过 `15,360` UTF-8 字节，专门覆盖入向 `comparison` 综合页发现（`H1`、`H2`）、跨孤岛零交集桥接（`H3`）与会计估值到交易风控的跨子图衔接（`H4`）：

| 编号与跨源开发域 | 双入口种子页（Seed A ↔ Seed B） | 拟用黄金正式页与原始证据 | 静态一跳 A / B（Jaccard）与检索难点（2026-12-02） |
| --- | --- | --- | --- |
| **H1：无状态 MCP 鉴权 × 多源 Provider 遮蔽与困惑副手 × 跨边界工具编排** | [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries) ↔ [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary) | 正式页：上述两页 + [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms), [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order)<br>原始源：[microsoft-devblogs-agent-skills-python-provider-2026-05-24](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-devblogs-agent-skills-python-provider-2026-05-24.md), [x-lanlance-code-mode-json-plumbing-2026-08-24](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/x-lanlance-code-mode-json-plumbing-2026-08-24.md) | `11 / 13`（`0.412`）；综合比较页单向 `depends_on` 指向种子 A，检验入向 `comparison` 召回 |
| **H2：SRE 事故响应先止血 × 确定性遥测下推 × 带外追踪与静默截断探针** | [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response) ↔ [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging) | 正式页：上述两页 + [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response), [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows)<br>原始源：[google-sre-gemini-cli-outages-2026-01-22](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/google-sre-gemini-cli-outages-2026-01-22.md), [towardsdatascience-tool-calling-agent-debugging-2026-08-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-tool-calling-agent-debugging-2026-08-06.md), [machinelearningmastery-agent-regression-tests-2026-08-17](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-agent-regression-tests-2026-08-17.md) | `12 / 18`（`0.304`）；4 篇黄金页全员超 `15 KB`（合计 `86.2 KB`），高压检验首屏门禁与峰值载荷 |
| **H3：LifeOS 主协调保护域契约 × 文件系统命名空间归约 × 本地优先同步冲突治理** | [hermes-lifeos-executable-architecture](/concepts/hermes-lifeos-executable-architecture) ↔ [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy) | 正式页：上述两页 + [hermes-lifeos-layer-boundary-contract](/concepts/hermes-lifeos-layer-boundary-contract), [companyos-to-lifeos-filesystem-philosophy](/concepts/companyos-to-lifeos-filesystem-philosophy)<br>原始源：[yibie-companyos-lifeos-filesystem-philosophy-2026-02-12](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/yibie-companyos-lifeos-filesystem-philosophy-2026-02-12.md), [reverse-linear-sync-engine-2026-09-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/reverse-linear-sync-engine-2026-09-06.md) | `12 / 7`（**`0.000`**）；LifeOS 架构簇与本地同步页无一跳边相连，强制检验多子查询分治定位 |
| **H4：跨准则现金流估值口径 × 盈利现金转化与反向保理核查 × 账户分层与开仓在途风险门禁** | [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis) ↔ [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist) | 正式页：上述两页 + [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion), [investment-risk-control-framework](/concepts/investment-risk-control-framework), [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system)<br>原始源：[dtdt666-ordinary-investor-how-to-invest-2026-03-10](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/dtdt666-ordinary-investor-how-to-invest-2026-03-10.md) | `11 / 18`（`0.115`）；公司分析子图与风控子图仅靠弱边衔接，且触发 3 处局部 `[!volatile]` 财报季核验块 |

对齐第 4 节格式，`H1–H4` 跨源核心综合断言、正式页章节锚点与双轨原始/外链证据映射如下（外链权威规范归属各主维护页 `sources`，`raw-view` 下对仅存于编译外链的条款须诚实留白而非伪造 `raw/` 引用）：

| 题号 | 跨源核心综合断言（Target Synthesis Claim） | 黄金正式页章节锚点（Formal Section Anchors） | 底层原始证据与编译外链锚点边界 |
| --- | --- | --- | --- |
| **H1** | 区分无状态请求与授权流程；授权码流程核对 PKCE（技术可行时须用 S256）、RFC 8707 resource、服务端受众校验和条件化 iss 校验，禁止令牌透传；多源技能聚合须防 First-Wins 命名空间静默遮蔽与默认困惑副手，以带外 ScopeGate 做逐次参数值授权；多步未缓存大载荷过滤优先用沙箱代码编排而非逐轮 JSON 搬运 | [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries) `## 1. 从有状态握手到逐请求无状态架构（2025-11-25 vs. 2026-07-28）`、`### 3.1 远程 MCP 强制授权链与 DCR 弃用`、`### 3.2 严禁令牌透传（No Token Passthrough）与跨步状态句柄绑定`；[agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary) `### 1. 多源组合算子与“先入为主”命名空间遮蔽风险`、`### 2. 最小权限/最小权威原则（PoLP / PoLA）与困惑副手（Confused Deputy）`；[agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense) `### 3.1 CaMeL：控制流/数据流分离与能力安全`、`### 4.1 MCP 协议与工具元数据攻击面`；[agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms) `### 2.1 输入量、缓存与实付账单`；[hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order) `### 6. Programmatic execution layer: Code Mode` | 同源 `raw/`：[microsoft-devblogs-agent-skills-python-provider-2026-05-24](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-devblogs-agent-skills-python-provider-2026-05-24.md), [x-lanlance-code-mode-json-plumbing-2026-08-24](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/x-lanlance-code-mode-json-plumbing-2026-08-24.md)；编译层一手外链（MCP `2026-07-28` 规范、ScopeGate、CaMeL、PTC）见各黄金页 `sources`（`raw-view` 对应子项判有界留白） |
| **H2** | 线上故障响应在取证分析期赋予高只读自主度压缩 T_triage，止血执行期收敛至闭集动作、人工枢轴确认与持续流量浸泡 G_soak；数据面强制查询算子下推 Q_push 与快照句柄抑制遥测幻觉及日志注入 I_log；跨 MCP 追踪通过 params._meta 带外传播且默认 NO_CONTENT，部署前单列 HTTP 200 静默截断探针防编造 | [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response) `### 1.2 MTTM 四阶段延迟分解与阶段非对称授权`、`## 3. 遥测上下文爆炸与确定性查询下推（Q_push）`、`### 4.1 闭集缓解动作空间与分层安全围栏`；[hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response) `## 3. 运维遥测流的间接提示注入与 MCP 困惑副手攻击面（I_log）`、`### [推论] 事故响应四阶段控制流与安全裁决矩阵（Q_push / I_log / R_undo / G_soak）`；[agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging) `### OpenTelemetry GenAI 语义约定、隐私载荷门禁与 MCP 带外传播（T_otel）`、`## 2. 部署前结构回归探针矩阵与混沌故障注入`；[agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows) `### 理论根基：Parasuraman–Sheridan–Wickens 四阶段×十级自动化模型（LOA）` | 同源 `raw/`：[google-sre-gemini-cli-outages-2026-01-22](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/google-sre-gemini-cli-outages-2026-01-22.md), [towardsdatascience-tool-calling-agent-debugging-2026-08-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-tool-calling-agent-debugging-2026-08-06.md), [machinelearningmastery-agent-regression-tests-2026-08-17](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-agent-regression-tests-2026-08-17.md)；编译层外链（OpenRCA、RCAgent、OTel GenAI、[AgentChaos](https://arxiv.org/html/2608.06790v1)、[RetryRealistic](https://arxiv.org/html/2611.28341v1)）见黄金页 `sources` |
| **H3** | 个人长期智能体架构默认维持单一主协调上下文并以 wiki/skill 承载稳定中间形态，仅在真实运行时状态或权限保护域互斥时拆分 profile；文件树视图不等于外部副作用直接覆写或粗粒度 rwx 治理；离线多端同步分离确认镜像、持久化 Outbox 与左折叠变基乐观视图，非交换工具副作用禁用盲目 LWW/CRDT 而走中心权威确认 | [hermes-lifeos-layer-boundary-contract](/concepts/hermes-lifeos-layer-boundary-contract) `## 理论与安全根基：Lampson 保护域、访问控制矩阵与命名空间视图`、`## 核心拓扑契约`、`### 6. profile（运行时状态与保护域隔离层）`；[hermes-lifeos-executable-architecture](/concepts/hermes-lifeos-executable-architecture) `## 理论与系统根基：近可分解系统、快慢时间尺度解耦与稳定中间形态`；[companyos-to-lifeos-filesystem-philosophy](/concepts/companyos-to-lifeos-filesystem-philosophy) `## [推论] 工程与安全边界校准：避免滥用“万物皆文件”隐喻`；[local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy) `### 1. 三层状态`、`### 分布式系统理论根基：Bayou Committed/Tentative 状态投影与 CRDT 半格边界`、`### 3. 重放、去重与幂等` | 同源 `raw/`：[yibie-companyos-lifeos-filesystem-philosophy-2026-02-12](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/yibie-companyos-lifeos-filesystem-philosophy-2026-02-12.md), [reverse-linear-sync-engine-2026-09-06](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/reverse-linear-sync-engine-2026-09-06.md)；编译层原典（Lampson 访问控制矩阵、Plan 9 命名空间、Bayou、Shapiro CRDT）见黄金页 `sources` |
| **H4** | 跨市场自由现金流估值须先统一利息、股利与租赁本金分类（校准 US GAAP、CAS 与 2027 年生效的 IFRS 18 / IAS 7.33A–34A 口径切换及重租赁错配），不重算税盾与营运资本，并结合反向保理披露与费用自然属性拆解核查虚增 CFO；交易执行前先留足流动性安全垫 L 与核心仓绝对百分点再平衡带宽 δ，进攻仓计入新单后须严格满足 OpenRisk < R_open 且总敞口不超 G_max | [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis) `### 2. 利息、税与营运资本不重算`、`### 2.1 跨准则现金流分类与租赁本金错配（US GAAP / CAS / IFRS 18）`、`### 3.1 股权激励（SBC）稀释与阶段性负 FCF 的估值边界`；[earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion) `### 2.1 供应链金融（反向保理）与损益费用自然属性拆解核查`；[investment-risk-control-framework](/concepts/investment-risk-control-framework) `## 风控优先级与强类型参数契约表（Single Source of Truth）`；[pre-trade-risk-checklist](/queries/pre-trade-risk-checklist) `### 4. 参数化门禁核对（Checklist Gate）`；[ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system) `### 从宽基指数底盘到个股基本面分析的路由边界（本页推论）`、`### 再平衡机制与交易摩擦边界（外部研究补充）` | 同源 `raw/`：[dtdt666-ordinary-investor-how-to-invest-2026-03-10](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/dtdt666-ordinary-investor-how-to-invest-2026-03-10.md)；触发 `IFRS 18 / IAS 7`（`2027-01-01` 生效）与 `FASB ASU 2024-03 / 2025-01`（`2026-12-15` 生效）共 3 处局部 `[!volatile]` 块及 `OpenRisk < R_open` 严格不等式核验 |

端到端自由检索实验臂仅向受测会话输入以下隐去全部页面路径与双种子提示的纯自然语言问句：

- **H1 自然语言问句**：在将远程工具协议与多来源技能包接入生产智能体网关时，如何对齐逐请求无状态单 POST 传输、授权响应防混淆条件校验与禁止上游令牌透传三条边界？面对多个技能源合并时的先注册优先去重，如何防范命名空间静默遮蔽与仅验 Schema 不验参数值的默认困惑副手越权？当任务涉及多步工具调用并需过滤大体积中间输出时，又应如何结合前缀缓存命中率权衡沙箱代码编排与逐轮工具调用？
- **H2 自然语言问句**：将命令行智能体引入线上生产事故应急响应时，为什么应在信息获取与诊断阶段开放高只读自主度，而在止血执行阶段强制收敛为闭集通用缓解动作、人工枢轴确认与持续流量浸泡验证？面对单窗口数 GB 级日志与指标，如何通过确定性查询下推与观察快照句柄抑制遥测解释幻觉与日志间接注入？跨模型网关与无状态工具服务传播分布式追踪上下文时应遵守哪条字段红线，部署前又为何必须专门注入 HTTP 200 静默截断探针？
- **H3 自然语言问句**：设计覆盖家庭、财务、职业与个人成长的长期智能体系统时，为什么默认维持单一主协调上下文并以正式知识页和已验证技能作为稳定中间形态，而不是按生活主题拆分多个独立运行时 profile？在借鉴“万物皆文件”组织个人与企业状态时，为什么不能把文件视图与粗粒度 Unix 权限直接等同于外部副作用治理？若客户端支持离线编辑与多端并发同步，应如何组合确认镜像、持久化待提交队列与左折叠变基投影防止乐观脏数据残留，并区分满足半格条件的自动合并与非交换业务动作的中心权威裁决？
- **H4 自然语言问句**：跨美股、A 股与港欧股评估企业自由现金流并衔接仓位执行时，如何校准不同会计准则（含 2027 年初生效的国际准则现金流分类新规）在利息、股利及承租人租赁本金归属上的错配，并利用供应商反向保理附注与损益费用自然属性拆解排查虚增经营现金流？在将基本面判断转化为实际买单前，如何先隔离家庭流动性安全垫与核心仓绝对百分点再平衡带宽，并核验进攻仓计入新单后的合并在途风险率与总名义敞口边界？

### 12 题开发集 Top-4 / Top-6 复算（2026-12-02）

从仓库根目录运行 `python3 _meta/scripts/wiki_navigation_ablation.py`。脚本使用本提交的目录和正式页（排除本页），从结构化用例文件读取输入：`_meta/retrieval-benchmark.json` 提供 `Q1–Q8` 自然语言问句与黄金页，`_meta/navigation-ablation-cases.json` 提供 `H1–H4` 自然语言问句/黄金页及 `CLAIM_12` 断言（与第 2、4、7 节对应；`CLAIM_12` 为非盲诊断）。脚本输出输入指纹、汇总表以及受控入边策略在自然语言题上的逐题排名、命中数和字节。

排序可使用预建的全文词项索引；下表只计**候选确定后返回给读取器的 UTF-8 字节**，不是端到端成本。全读返回每篇候选全文。渐进臂对不超过 15,360 B 的页也全读；长页先返回前 60 行，依据首屏分数继续读前四名或分数达到最高分 40% 的页。继续时先返回带行号的 H2 标题及 `[!volatile]` 匹配行，并计入返回字节（即使已有章节路由也需定位行号）。仅按标题词项匹配选择一个有正分的后续章节，并为首屏外的易变标记取局部窗口；每个窗口最多 40 行，重叠部分不重读。不用未返回的章节正文选段。

本次 `input_sha256`（题目、黄金页、检索目录项及正文内容）为 `cee3a09619d6f449a0d06b1ae8fbfd88f873ead2c42e63cb8941a7ebee5249f1`。

| 题集 | 排序策略与截断 | R@K | P@K | 全读 B（均值 / P95） | 渐进 B（均值 / P95） |
| --- | --- | ---: | ---: | ---: | ---: |
| CLAIM_12 | catalog_rerank@4 | 0.629 | 0.708 | 70646 / 86724 | 44304 / 55186 |
| CLAIM_12 | catalog_rerank@6 | 0.749 | 0.569 | 104220 / 121670 | 58837 / 73002 |
| CLAIM_12 | relations_damped@4 | 0.689 | 0.771 | 69443 / 85322 | 41392 / 53137 |
| CLAIM_12 | relations_damped@6 | 0.767 | 0.583 | 95124 / 125624 | 52658 / 69581 |
| CLAIM_12 | damped_in_bounded@4 | 0.701 | 0.792 | 69617 / 85322 | 43014 / 55561 |
| CLAIM_12 | damped_in_bounded@6 | 0.817 | 0.625 | 98883 / 125624 | 54902 / 70074 |
| NAT_12 | catalog_rerank@4 | 0.664 | 0.750 | 69056 / 82473 | 45742 / 52603 |
| NAT_12 | catalog_rerank@6 | 0.735 | 0.556 | 99751 / 123047 | 63440 / 72519 |
| NAT_12 | relations_damped@4 | 0.606 | 0.688 | 70463 / 83635 | 43572 / 55228 |
| NAT_12 | relations_damped@6 | 0.739 | 0.556 | 96767 / 125265 | 55458 / 68518 |
| NAT_12 | damped_in_bounded@4 | 0.606 | 0.688 | 70780 / 85227 | 43750 / 55228 |
| NAT_12 | damped_in_bounded@6 | 0.786 | 0.597 | 99030 / 125265 | 57394 / 73372 |

R、P 是逐题正式页召回率和精确率的算术平均（P 的分母为 K）；两组字节列分别是每题总返回的均值与线性插值 P95。它们不代表黄金章节已入窗、Freshness Gate 通过或回答正确；未测量的指标不作结论。

- **状态与冻结边界**：`[推论]` 本节端到端多轮问答规程当前仍为 **NOT_RUN**（上方受控双入边消融与 `Top-4 vs Top-6` 渐进读取数据为 `2026-12-02` 离线确定性只读模拟预演），不改动 `_meta/retrieval-benchmark.json`、第 3 节 `2026-11-26` 拓扑快照指纹、第 5–6 节 `2026-11-06` / `2026-11-09` 历史基线或本页 `verified_at: 2026-11-06`；后续实跑结果须作为新日期运行包独立归档。

## Relations

- refines: [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)
- depends_on: [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- related: [agent-context-engineering](/concepts/agent-context-engineering), [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-wiki-knowledge-freshness-improvement-plan](/queries/hermes-wiki-knowledge-freshness-improvement-plan), [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-wiki-page-writing-standards](/concepts/hermes-wiki-page-writing-standards), [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation), [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles), [hermes-python-engineering-capability-checklist](/concepts/hermes-python-engineering-capability-checklist), [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence), [dijkstra-ai-programming-formalization](/concepts/dijkstra-ai-programming-formalization), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [agent-resource-optimization](/concepts/agent-resource-optimization), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state), [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills), [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity), [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection), [agent-shared-wiki-index](/operations/agent-shared-wiki-index), [managed-agents-knowledge-wiki-vs-governed-markdown-wiki](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki), [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [agent-harness-search-regularization](/concepts/agent-harness-search-regularization), [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms), [companyos-to-lifeos-filesystem-philosophy](/concepts/companyos-to-lifeos-filesystem-philosophy), [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion), [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis), [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response), [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [hermes-lifeos-executable-architecture](/concepts/hermes-lifeos-executable-architecture), [hermes-lifeos-layer-boundary-contract](/concepts/hermes-lifeos-layer-boundary-contract), [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response), [investment-risk-control-framework](/concepts/investment-risk-control-framework), [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system), [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist)

