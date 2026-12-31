---
title: Agentic GraphRAG：架构选型与适用边界
created: 2026-11-19
updated: 2026-12-26
type: concept
tags:
  - agent
  - architecture
  - knowledge-base
  - context-engineering
  - memory
  - evaluation
  - research
sources:
  - docs:https://towardsdatascience.com/a-practitioners-guide-to-6-agentic-graphrag-patterns/
  - docs:https://techcommunity.microsoft.com/blog/azure-ai-foundry-blog/knowledge-graphs-in-foundry-iq-improve-evidence-recall-with-fewer-tokens/4573663
  - concepts/hermes-knowledge-freshness-and-claim-evidence.md
  - queries/wiki-cross-source-evidence-navigation-benchmark.md
  - https://arxiv.org/html/2404.16130v2
  - https://www.microsoft.com/en-us/research/blog/lazygraphrag-setting-a-new-standard-for-quality-and-cost/
  - https://www.microsoft.com/en-us/research/story/the-evolution-of-graphrag-advancing-systems-and-evaluation-together/
  - https://arxiv.org/html/2410.05779v3
  - https://arxiv.org/html/2401.18059v1
  - https://arxiv.org/html/2405.14831v1
  - https://arxiv.org/html/2502.14802v2
  - https://arxiv.org/html/2506.05690v3
  - https://arxiv.org/html/2506.02404v2
  - https://arxiv.org/html/2502.11371v3
  - https://arxiv.org/html/2510.10114v1
  - https://arxiv.org/html/2606.00610v1
  - https://arxiv.org/html/2601.02744v3
  - https://arxiv.org/html/2604.09666v1
status: stable
description: 按证据缺口选择直接检索、纵向下钻或有界多跳，区分建图与查询成本、单题事实覆盖与整题找齐率，并单测无证据弃答。
aliases:
  - agentic-graphrag
  - hierarchical-graphrag
  - multi-hop-graph-retrieval
  - 图增强检索选型
  - 多跳GraphRAG边界
volatility: medium
verified_at: 2026-11-24
review_by: 2027-03-24
---

# Agentic GraphRAG：架构选型与适用边界

## Summary

Agentic GraphRAG 让智能体根据已有证据决定下一步查什么。**先看问题缺的是哪种证据。** 已知对象先直查权威记录，长文档可用层级结构定位原文，跨实体问题再考虑有界多跳。选型时对照直接检索，检查找齐所需事实的题目是否更多、没有依据时能否停下来，以及多花多少建图和查询成本。是否把历史运行记录建成可查询的关系，是另一个受生命周期与权限治理约束的独立决策。检索与重排入窗治理见 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)，检索门禁见 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)。

章节路由：`先选检索方式` · `再选要记什么` · `在现有 Wiki 中怎么采用` · `来源与证据边界` · `Relations`

## 先选检索方式

以下选型是对[原文 Pattern 5–6](https://towardsdatascience.com/a-practitioners-guide-to-6-agentic-graphrag-patterns/)的归纳，例子为假设场景。

| 问题 | 先选 | 主要限制 |
| --- | --- | --- |
| 已知要查哪个对象或哪条规定 | 窄词搜索或固定查询；直接打开权威记录 | 结果足以支持答案时，不额外遍历关系。 |
| 先判断哪个区域异常，再确认具体记录 | **纵向下钻**：从高层摘要定位候选分组，逐层打开原始证据 | 摘要可能过期或掩盖局部异常。用原始记录核实，不把摘要当终局证据。 |
| 从已知工单确认哪些对象受同一故障影响 | **横向多跳**：按关系类型逐步查找，每一步核对中间结果；走不通时回溯 | 顺序调用会抬高延迟，过宽的关系会让候选膨胀。设跳数和调用预算，检测循环；证据已足或预算用尽时停止，明确剩余缺口。 |

纵向下钻解决的是**先在哪个层级找**，横向多跳解决的是**沿哪条关系找**。两者可以组合，但不需要为简单查询支付多步检索的代价。证据怎么绑定到具体断言，见 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)。

### 按证据缺口选择检索方式

上面的选型决定**怎么走检索路径**；[微软 Foundry IQ 的评测](https://techcommunity.microsoft.com/blog/azure-ai-foundry-blog/knowledge-graphs-in-foundry-iq-improve-evidence-recall-with-fewer-tokens/4573663)补充了**需要补哪种证据**：

- **直接匹配原文**：答案集中在少数段落时，先用普通检索或 RAG。
- **找齐可枚举的事实**：跨文档计数、求交集、溯源或核对否定声明（“哪项明确不适用”）时，考虑实体图谱。按预先定义的实体与关系类型查询；结果的完整性仍受原始语料、抽取和实体对齐的限制。
- **覆盖分散的主题**：综合多份文档中的不同风险、权衡或跨期变化时，考虑主题图谱。用主题层级找互补段落，再回到原文核对；主题更广本身不代表证据更相关。

[微软 Foundry IQ 的 SEC 文件测试](https://techcommunity.microsoft.com/blog/azure-ai-foundry-blog/knowledge-graphs-in-foundry-iq-improve-evidence-recall-with-fewer-tokens/4573663)用六类结构化问题比较实体图与混合检索加语义重排。普通 RAG 每题平均找回 **72.0%** 的参考事实，却只有 **26.8%** 的题找齐了全部事实。前者按题平均计算覆盖率，后者只统计证据找齐的题目占比，都不能替代回答正确率。计数和交集问题尤其要检查后一项。另一组直接陈述事实的题目上，实体图与 RAG 的回答正确率分别为 98% 和 96%。主题图的测试另用六个数据集与向量检索对照，不能拿来和实体图排总名次。

### 五类图谱索引架构与成本—延迟演进对照

以下按索引保留什么、查询时还需做什么分组。**建了层级索引，不代表查询一定逐层下钻。** 成本估算要把一次性建图、更新、每次准备上下文和生成答案分开。

| 索引思路 | 原始方法 | 选型时核查 |
| --- | --- | --- |
| 社区预摘要 | [Microsoft GraphRAG §3.1.5–3.1.6](https://arxiv.org/html/2404.16130v2)预先生成实体社区摘要，查询时分别作答再汇总 | 全局归纳可复用摘要。核查细节时能否定位原文，语料变化后哪些摘要要更新？ |
| 推迟模型调用 | [LazyGraphRAG 表 1](https://www.microsoft.com/en-us/research/blog/lazygraphrag-setting-a-new-standard-for-quality-and-cost/)将部分模型工作移到查询时。[GraphRAG Zero 的实时配置](https://www.microsoft.com/en-us/research/story/the-evolution-of-graphrag-advancing-systems-and-evaluation-together/)用嵌入构图，只在最后生成答案时用生成模型 | 微软报告的 Zero 平均 0.93 秒包含查询嵌入和上下文准备，未计答案生成。比较服务延迟时需测完整请求。 |
| 实体和关系双层索引 | [LightRAG §3.2](https://arxiv.org/html/2410.05779v3)用局部关键词匹配实体、全局关键词匹配关系，再补取邻域信息 | 主题覆盖更广时，是否也带入不相干的邻居？ |
| 递归聚类摘要树 | [RAPTOR 图 2 及查询策略对比](https://arxiv.org/html/2401.18059v1)比较逐层选子节点和跨层统一排序。后续实验采用跨层检索（Collapsed Tree） | 若需要逐层导航，单独验证上层选错时会漏掉哪些叶节点。RAPTOR 主实验分数不能归因于逐层下钻。 |
| 关联原文段落 | [HippoRAG 2 §3.2–3.5](https://arxiv.org/html/2502.14802v2)同时索引短语和段落，用筛选后的三元组与段落初始化个性化 PageRank。若无三元组可用，直接按嵌入检索段落。[LinearRAG §3.1](https://arxiv.org/html/2510.10114v1)连接实体、句子和段落，省去显式关系抽取 | 比较关系抽取开销与找回原句的能力。没有显式关系标签，仍要验证实体对齐和段落归属。 |

### 系统性实证边界：任务交叉拐点、枢纽爆炸（Hub Explosion）与适用禁区

1. **把任务、语料和后端分开比较。** [When to use Graphs in RAG 表 2](https://arxiv.org/html/2506.05690v3)中，GPT-4o-mini 在 Novel 事实题上，重排 RAG 与 HippoRAG 2 的准确率为 60.92% 和 60.14%。在 Medical 事实题上，顺序反过来，分别为 64.73% 和 66.28%。同文表 12 的 Novel 小语料 RAG 行四项数值与表 2 的 Medical 重排 RAG 行完全一致，且与表 2 的 Novel 行不同。仅凭这些表无法确定通用的语料规模分界点。[RAGSearch §5.2.2](https://arxiv.org/html/2604.09666v1)所说的 32.3% 以表现第二的图检索变体为对照，不能概括为多轮搜索平均缩小这么多差距。
2. **防止枢纽节点带入过多候选。** [HippoRAG 的 Node Specificity](https://arxiv.org/html/2405.14831v1)按节点来源段落数的倒数调整查询节点概率。[MemGraphRAG 式 7](https://arxiv.org/html/2606.00610v1)在初始化**类型节点**时按度数施加对数惩罚。[Synapse §3.2](https://arxiv.org/html/2601.02744v3)传播时考虑出度。来源段落数、类型节点度数和出度是不同量，迁移到 Wiki 前先核对边的含义。
3. **单测无证据题。** [RAG vs. GraphRAG 表 21–22](https://arxiv.org/html/2502.11371v3)在 MultiHop-RAG 上把普通检索与社区图局部检索的上下文拼接。对 Llama 3.1-70B，相比普通 RAG，整体准确率从 65.77% 升至 77.62%，要求回答信息不足的 `Null` 子集却从 91.36% 降至 59.47%。评估融合时分别报告两项，并按 [agent-research-evidence-gate](/concepts/agent-research-evidence-gate) 核查作答证据。
4. **模型大小和学科不能单独决定取舍。** [表 11](https://arxiv.org/html/2506.05690v3)只在 Medical 上比较三个规模的 Qwen2.5，其中 HippoRAG 2 共用一份离线图，不能把 7B 定为通用门槛。[另一项教材评测 GraphRAG-Bench §4.5](https://arxiv.org/html/2506.02404v2)报告被测图方法在数学题上均低于直接使用模型。符号推导受到检索材料干扰是作者的解释，不能据此排除所有数学任务。
5. **对换候选顺序复查。** [RAG vs. GraphRAG §5.3、图 4](https://arxiv.org/html/2502.11371v3)在摘要评测中对换两份候选的展示顺序，模型偏好有时反转。不要只看单一顺序下的裁判胜率。

## 再选要记什么

[原文 Pattern 1–4](https://towardsdatascience.com/a-practitioners-guide-to-6-agentic-graphrag-patterns/)区分四类可关联的历史记录。值得持久化的是以后确实需要查询的关系，而不是把所有事件或对话都放进图里。

| 记录 | 以后要回答的问题 | 复用边界 |
| --- | --- | --- |
| 决策先例 | 以前在什么条件下批准过类似例外？ | 保留审批记录、适用条件和有效期；旧先例不替代现行政策或授权。 |
| 工具执行轨迹 | 类似任务中，哪种调用路径成功，哪些失败？ | 保留调用条件与结果；暂时性超时不等于该工具持续不可用。 |
| 用户与项目约束 | 哪些已确认的偏好或项目要求对本轮仍适用？ | 按用户、角色和项目限定作用域与访问权限；新规则可替代旧偏好。存得下不等于本轮该加载，见 [agent-context-engineering](/concepts/agent-context-engineering)。 |
| 事故历史 | 相似症状曾关联哪些组件、影响对象和处理团队？ | 症状相似只提供分诊线索，不等于当前根因已确认；用当前证据复核。 |

## 在现有 Wiki 中怎么采用

**[推论]** 本知识库本身即为由人类与 Agent 显式维护类型化边（`## Relations`）加完整 Markdown 段落节点的轻量图谱，天然规避了自动化 OpenIE 抽取噪声与社区预摘要的构建税，但同样面临高度数枢纽页一跳展开的候选膨胀（[wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark) 第 3 节 `2026-11-26` 实测 Q1/Q3/Q5/Q6 枢纽侧入口一跳可达 `26–36` 页、体积 `371.9–624.9 KiB`，黄金正式页精确率降至 `0.11–0.16`）。落地遵循以下三条边界：

1. **按证据缺口分流**：单页已知主题优先走 `locate`（`_meta/catalog.json` 元数据与词法检索）直读目标章节；仅跨源依赖、替代链与冲突消解进入 `expand`（算子顺序与度阻尼公式见 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)）。
2. **保留段落保真与类型化边阻尼**：不将正式页压缩为脱离上下文的纯三元组；实验多跳检索配方时，优先区分强语义依赖边（`supersedes` / `conflicts_with` / `depends_on` / `refines`）与弱横向关联边（`related`），并对高连接度枢纽施加对数度阻尼（`D_hub`），入窗前配合句子级保真裁剪控制硬负样本腐烂（见 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)）。
3. **同预算离线对照评测**：在 [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark) 上评估图展开改进时，固定候选页数与证据字节上限，保持与元数据基线相同的正文评分函数以消除混杂变量，分别报告平均证据召回率、完整证据召回率、引用支持度、无证据弃答表现与上下文开销。本页结论属于架构选型与评测指导，不要求引入外部图数据库、自动写回知识或改变默认检索流程。

## 来源与证据边界

- Partha Sarkar，[A Practitioner's Guide to 6 Agentic GraphRAG Patterns](https://towardsdatascience.com/a-practitioners-guide-to-6-agentic-graphrag-patterns/)，*Towards Data Science*，2026-11-15（2026-11-24 在线复核全文）。原文用于识别六种企业架构模式及其治理取舍；文中延迟与 Token 降幅估计未提供对照实验，不作选型阈值。
- Foundry IQ 知识图谱团队，[Knowledge graphs in Foundry IQ improve evidence recall with fewer tokens](https://techcommunity.microsoft.com/blog/azure-ai-foundry-blog/knowledge-graphs-in-foundry-iq-improve-evidence-recall-with-fewer-tokens/4573663)，*Microsoft Foundry Blog*，2026-11-17（11-18 更新 v2.0，2026-11-24 在线复核全文与附录方法表）。SEC 与财报电话会指标依赖特定本体精化与厂商评测管线（`GPT-5.6-Luna`），不直接外推为本 Wiki 收益或建图总成本。
- 上文按原论文的章节、图表或厂商实验说明标注依据。准确率、证据召回、模型偏好和延迟衡量不同目标。各实验未在本 Wiki 独立复现。

## Relations

- refines: [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)
- depends_on: [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)
- related: [agent-context-engineering](/concepts/agent-context-engineering), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state), [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark)

