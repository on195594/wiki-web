---
title: Deterministic Analytics and LLM Reasoning Boundary
created: 2026-05-25
updated: 2026-11-29
type: concept
tags:
  - agent
  - llm
  - architecture
  - structured-output
  - verification
  - typed-boundary
sources:
  - raw/articles/towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22.md
  - raw/articles/motherduck-jev-for-analytics-2026-09-29.md
  - raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md
  - raw/articles/nature-rag-multi-agent-structural-health-monitoring-2026-10-15.md
  - raw/articles/towardsdatascience-report-100-clients-one-semantic-model-2026-11-05.md
  - https://www.engineering.upenn.edu/~zives/03f/cis550/codd.pdf
  - https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks
  - https://www.inf.unibz.it/~franconi/teaching/2006/kbdb/Codd72a.pdf
status: stable
description: 区分概率性语义判断与确定性分析，将有界分类结果复用、复核，不把结构化标签当作已验证事实。
aliases:
  - deterministic-llm-boundary
  - 确定性分析与LLM推理边界
  - 概率语义分类与确定性聚合
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# Deterministic Analytics and LLM Reasoning Boundary

## Summary

AI 分析系统应把概率性语义判断和确定性数据分析分开：模型可以理解意图、生成结构化分析规约、进行有界语义分类并解释结果；按明确规则执行的过滤、列选择、聚合、数值计算和按格式抽取由可复现的程序承担。自由文本中的诉求归类不是按格式抽取，仍可能判断错误；落成强类型列不会自动使标签成为已验证事实。

本页编译自 Towards Data Science 文章 [towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22.md)。原文场景是制造业运营成熟度评估，但可迁移的 AI Agent 知识是：**自然语言问题 → 结构化分析规约 → 确定性执行器 → LLM 解释层**。

MotherDuck 的 [motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/motherduck-jev-for-analytics-2026-09-29.md) 补充了自由文本入口：**定义候选类别 → 概率性分类与复核 → 保存结果 → 确定性聚合**。两个模式解决不同输入问题，不要求每个分析任务都经过模型分类。

Towards Data Science 的 [towardsdatascience-report-100-clients-one-semantic-model-2026-11-05](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/towardsdatascience-report-100-clients-one-semantic-model-2026-11-05.md)（Val Ye，2026-11-05）进一步将确定性分析扩展到多受众配置驱动语义层：**单一事实表固定粒度 + 指标公式与受众命名解耦 + 聚合后计算比率（防比率陷阱） + 显式声明输入依赖与缺口披露**。

## Core pattern

### 1. LLM plans, but does not directly analyze raw data

在原文的结构化表格分析模式中，LLM 的职责是把用户问题翻译成受限的结构化规则，例如分析类型、章节、数据类别和行过滤条件。它不直接读取高维 Excel 并自行决定哪些行列相关；这不排除在另一种有界任务中将单条自由文本交给分类模型。

AI Agent 迁移原则：

- 不让模型直接在复杂数据集上“自由推理”。
- 先让模型输出可检查的 JSON / schema / selection rule。
- 模糊输入应返回 warning 或 error，而不是猜测。

这补充 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)：typed schema 不只是输出格式约束，也可以成为 LLM 与确定性分析层之间的合同。

### 2. Deterministic engine owns filtering, aggregation, and extraction

原文的 Analysis Engine 使用预置 Python / Pandas 脚本执行规则：读取评估 Excel、语义映射文件和 Selection Rule，然后做列匹配、行过滤、均值计算或文本抽取。它不改写规则、不推断额外列，也不输出解释性自然语言。

AI Agent 迁移原则：

- 数值计算、过滤、聚合、去重、抽样和文件解析应优先落到确定性代码。
- 执行器只消费结构化输入并输出结构化结果。
- 如果执行器找不到匹配列、规则冲突或数据为空，应显式失败，而不是让 LLM 补全。

从关系代数与形式化数据模型理论看，确定性分析引擎的数学基础源自 Edgar F. Codd（1970，*Communications of the ACM* 13(6): 377–387，[*A Relational Model of Data for Large Shared Data Banks* PDF](https://www.engineering.upenn.edu/~zives/03f/cis550/codd.pdf)、[IBM Research 官方记录](https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks)；1972，*Relational Completeness of Data Base Sublanguages*，[IBM Research Report RJ987 PDF](https://www.inf.unibz.it/~franconi/teaching/2006/kbdb/Codd72a.pdf)）所奠定的**关系代数（Relational Algebra）与一阶关系演算（First-Order Relational Calculus）等价性（即 Codd 完备性定理）**。关系代数中的投影（$\pi$）、选择（$\sigma$）、连接（$\bowtie$）与集合运算具备严格闭包性与无歧义语义，而扩展的聚集操作（如加和 $\sum$、计数 $\text{count}$）要求被操作的属性域具备明确的代数加法可结合性与可交换性。把这种形式化语义与大模型推理区分开，正是为了杜绝概率性自回归模型在处理可结合代数计算时固有的算术漂移。

这补充 [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop)：后者强调受限工具箱和 evaluator；本页强调计算结果应由确定性执行器生成，输入质量与语义判断则需另行验证。程序可复现不代表输入标签正确。

### 3. Semantic mapping decouples natural language from physical columns

原文数据集包含 800+ 列和 160+ 自由文本字段。作者没有把全部列名直接交给 LLM，而是维护 Mapping File，把物理列映射到 `data_category`、`chapter_id`、`concept_execution` 等语义属性。

AI Agent 迁移原则：

- 高维表格不应直接暴露给模型作为上下文。
- 用语义映射层连接用户语言和物理数据结构。
- 映射文件是生产依赖，必须版本化、校验并随数据 schema 更新。

这补充 [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)：自然语言是入口，真正的控制面应尽快收敛为可验证结构。

### 4. LLM returns as interpreter, not source of truth

执行器输出真实数据后，Parent Agent 再把结果改写成用户能读的解释、建议或报告。此时 LLM 的价值是解释、沟通和排序，而不是创造底层事实。

AI Agent 迁移原则：

- 报告层可以用 LLM，但要引用确定性结果。
- 用户可读建议应能追溯到执行器输出。
- 解释层不得把缺失数据包装成确定结论。

## 自由文本的有界语义分类：概率性加工，确定性聚合

### 适用条件与职责

[motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/motherduck-jev-for-analytics-2026-09-29.md)（Mehdi Ouazza，MotherDuck，2026-09-29）演示：从 40 条金融投诉样本提出七个诉求类别，再用 Jev 对十万条文本分类，保存 `choice`、`confidence` 与 `probabilities`，后续用 SQL 分析。值得复用的是任务分工，不是厂商默认选型：

- 明确、可靠的规则或解析器已经能完成任务时，优先复用，不增加语义模型。
- 需要发现新类别、生成总结或解释时，生成式模型更符合任务形态。
- 同一种语义判断反复发生、候选答案可列举且定义清楚时，可评估有界分类；不强制将重叠意图塞入不合适的单标签体系。
- 分类结果落表后复用，过滤与聚合不重复调用模型；类别定义含混或遗漏时，受限模型仍会输出格式正确的错误标签。

### 质量分流与追溯

原文将 `confidence` 解释为候选分数的集中程度，用 SQL 将低于示例阈值 `0.8` 的记录送人工或更强模型复核；高于阈值仍可能出错，阈值需在目标数据上验证。作者还建议将需要跨查询复用的类别维护在表中并版本化。

工程建议（以下为 **[推论]**，不是文章已完成的验证）：

- 使用代表性人工标注样本，检查各类别错误、自动接受覆盖率和复核负担，而非只用模型共识代替正确性。
- 抽查高置信度样本；不把分数集中程度直接解释为已校准的正确概率。
- 需要重算或追溯时，为落表标签保留源记录标识、类别定义版本、模型版本和处理时间；类别或模型变更后重新评估适用性。
- 比较端到端成本时纳入分类、复核和重算，而非只比较单次推理报价；复用 [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) 与 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 的评估边界。

### 案例证据与不能外推的结论

- **作者报告的投诉测试**：十万行 Jev 分类为 `82.2 秒`；一万行 Jev 为 `12.5 秒`，gpt-5-nano 为 `6 分 9 秒`；一次下游 SQL 聚合为 `0.9 秒`。这些不保证所有文本、语言或查询具有相同性能。
- **另一项发布基准**：十万篇短新闻为 `40 秒`；文中引用每十万行 API 成本 Jev `$0.50`、gpt-5-nano `$1.58`、GPT-5.6 Terra `$37.58`。这些不是投诉测试的实测账单；“约 1%”是相对该前沿模型，不是相对 nano。
- **一致率不是准确率**：300 条样本中，两大模型一致率为 `72.7%`；Jev 在两者先达成共识的 218 条上为 `90.4%`，进一步筛到 Jev 置信度至少 `0.8` 的 161 条才为 `96.9%`。该筛选子集没有证明全量准确率，模型共识也不是人工金标准。
- **来源与产品边界**：这是厂商发布的实践文章，未独立复现；模型名称按原文保留。“System 1 / System 2”只是解释类比，不是严谨能力分类。快照保留正文、静态表格和代码，未保留交互图的完整呈现。
- **合规与采用边界**：按发表时的文章，`prompt_jev()` 属于 MotherDuck 付费计划，文本发往 TypeSafe 推理；实际采用前需核实当前接口和数据处理政策。文章不能证明中文任务质量或任一目标项目的适配性，本页不引入产品依赖、默认阈值、Skill 或运行配置。

核心判断：**把语义判断限制在必要环节；确定性聚合可以稳定地计算错误标签，却不能替它们证明真实性。** 类型与语义保证的区别参见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)。

### Candidate filtering and explicit escape labels

[motherduck-jev-analytics-use-cases-2026-10-06](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md) 补充了“先规则筛候选，再判断语义”的实例：产品提及先用正则召回，再区分同名实体、真正讨论与顺带提及；招聘云平台分类保留“多云、无明确主平台”和“仅顺带提及”类别，远程办公分类保留“未说明”，避免封闭候选集合强迫错误选择。

**[推论]** 候选筛选漏掉的记录不会被后续分类补回，评估应分开看召回与语义误判；不明确、不适用与未成功评分也不能混成普通业务类别。保留必要上下文并在目标数据上验证阈值，不能因为类别固定或结果落表就取消复核。

**[推论] 二阶段“规则初筛 + 置信度路由分类”的误差分解边界**：设自由文本记录 $x$ 先经过确定性规则/正则初筛 $R(x) \in \{0, 1\}$，命中者再由有界分类模型给出预测标签 $\hat{y}(x) \in \mathcal{Y}_{\text{biz}} \cup \{\texttt{escape}\}$ 与候选分数集中度 $c(x) \in [0, 1]$，并按阈值 $\tau_{\text{conf}}$ 分流（$c(x) \ge \tau_{\text{conf}}$ 自动落表，$c(x) < \tau_{\text{conf}}$ 送人工或强模型复核）。则下游 SQL 聚合消费的落表标签同时受三类不可相互抵消的误差约束：
1. **初筛漏召回（Pre-filter False Negatives，$\Pr(R(x)=0 \mid y \in \mathcal{Y}_{\text{biz}})$）**：过于严苛的关键词或正则在第一阶段丢弃的真实样本无法被后续 LLM 找回，直接造成聚合计数系统性低估；
2. **封闭候选集强迫归因（Closed-World Forced Misattribution）**：若候选空间未设置显式逃生标签 $\texttt{escape}$（如“未说明”“多云/无主平台”“仅顺带提及”或摘要识别中的 `insufficient_evidence`，参见 [llm-summary-identification-step](/concepts/llm-summary-identification-step)），无关或模糊记录会被强制塞入某个业务类别，造成假阳性膨胀；
3. **条件一致率幸存者偏差与未校准高置信错误（$\Pr(\hat{y}(x) \ne y \mid R(x)=1 \land c(x) \ge \tau_{\text{conf}})$）**：如前文 MotherDuck 案例所示，双大模型在全样本上的一致率仅为 $72.7\%$（$218/300$），而在双模型先达成共识且 $c(x) \ge 0.8$ 的子集（$161/300$，仅占原始样本 $53.7\%$）上测得的 $96.9\%$ 是**多重条件筛选后的局部模型一致率**，既非全量准确率，也未消除两模型共同盲区。因此必须对高置信自动接受桶（$c(x) \ge \tau_{\text{conf}}$）保持分层人工抽检，并为落表列绑定 `(source_id, taxonomy_version, model_version)` 以便类别定义演进时定点重算。

招聘案例的耗时比较未同时给出人工金标准准确率，不能证明模型与规则质量等价；HN 情绪与招聘需求是样本代理，不是总体意见、真实部署或市场份额。Agent 轨迹的计数与语义判断分工详见 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)；厂商性能、置信度与合规边界保留于来源笔记，不升级为产品采用结论。

## 多模态案例：先对齐证据，再融合与解释

[nature-rag-multi-agent-structural-health-monitoring-2026-10-15](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/nature-rag-multi-agent-structural-health-monitoring-2026-10-15.md)（Hacıefendioğlu 等，Scientific Reports，2026-10-15）提供一个历史砌体宣礼塔的单案例概念验证：振动分支把全局及成对传感器异常映射到结构区域；视觉分支把巡检照片的严重度与置信度映射到同一组区域；检索分支提供几何、材料、修缮历史和检查规程，作为解释约束，而非第三个独立损伤分数。Agent B 使用静态巡检照片，不应与项目的视频光流位移管线混为一谈。

该案例把异常计算、区域映射与数值融合交给明确程序，模型承担图像语义和上下文解释。RAG 不更新自编码器，也不直接重写 Agent A 的数值分数，但会改变视觉判断及其下游融合输入。因此，“计算与解释分开”不意味着模型不能影响最终分数；**透明的融合公式无法替概率性输入证明真实性。** 训练未固定随机种子，亦不能把明确的算术后处理夸大成整个学习系统逐次确定。

**[推论]** 对确需融合多源证据的系统，可先按共同对象、区域或事件标识对齐各分支，保留证据来源、观测范围、置信信息及分歧，再由明确规则计算、由模型解释。结构化对齐不使不同模态的分数天然可比，也不能把缺测或未确认压成零；应按目标任务验证映射与融合，不能照搬本案例的区域体系、权重或“全局异常优先”门控。

来源正文同时出现固定权重与可靠性约束自适应权重的描述，本笔记未核查实现，不能选一种当作已验证算法。研究没有独立同步损伤真实值；分数变化的评估边界由 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 维护，检索上下文的信任边界复用 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)。该案例不构成采用三智能体、默认门控或运行配置变更的依据。

## 多受众配置驱动的语义层契约：定义解耦、聚合纪律与缺口留白

[towardsdatascience-report-100-clients-one-semantic-model-2026-11-05](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/towardsdatascience-report-100-clients-one-semantic-model-2026-11-05.md) 是一份归属于该文章的结构化二手摘要，描述媒体采购机构用单一语义模型、单一指标目录和单报表模板服务 100+ 客户的实践。未保留原文与完整代码，本次直连返回 HTTP 403，不能据此声称已核对全文或实现；客户规模与效率收益属于作者自报。以下将其作为设计启发，具体字段与实现须回到原文或仓库核实，不作为默认系统契约：

### 1. 单一事实表与固定粒度（Fixed Grain）

- 底层只维护单张核心事实表，统一定义在 `client / campaign / channel / date` 粒度，仅存放可加性原始度量（`spend`, `impressions`, `sessions`, `conversions`, `revenue`）。
- 客户或业务线仅作为查询过滤条件（`where client = ...`），不为不同受众拆分物理表或派生 pipeline。

### 2. 指标公式与展示标签彻底解耦

- 指标的数学计算定义在全局目录（`metrics.yaml`）中唯一定义一次；受众的显示名称、核心转化事件定义（如 `Trial`、`Order`）与周起始日下沉至受众轻量配置（`clients.yaml`）。
- 目录通过 `{conversion}` 等占位符动态填充受众用词，解决“同式异名”（CPA vs. CPO、Sessions vs. Visits）与“同名异式”（按收入算的 ROI vs. 按毛利算的 ROI）的语义漂移，使报表逻辑完全配置化。

### 3. 避开比率陷阱（The Ratio Trap）与聚合纪律

- **[推论]** 对 CPA、ROAS、CVR 等比率，跨粒度汇总时不能直接平均权重不同的日级比率。例如两天各花费 $1,000、分别产生 50 与 10 次转化，日级 CPA 为 $20 与 $100；简单平均为 $60，汇总 CPA 则为 $2,000 / 60 ≈ $33.33。问题在于错误的汇总语义，而不是比率是否持久化。
- **[推论] 可加性度量（Additive）与非可加性度量（Non-additive）的区分**：先声明指标粒度、去重规则和可加维度，再选择聚合方法。
  - **完全可加度量（Fully Additive）**：如固定统计口径下的花费（$\text{spend}$）、展示数（$\text{impressions}$）、转化事件数（$\text{conversions}$），可对互不重叠的明细分区求和。仅当 $A \cap B = \varnothing$ 时，才有 $\sum_{x \in A \cup B} v(x) = \sum_{x \in A} v(x) + \sum_{x \in B} v(x)$；重叠渠道归因或重复快照不能据此直接相加。
  - **半可加度量（Semi-Additive）**：如账户期末余额、库存水平，可在口径一致且不重复的账户或类别间求和，但不能跨时间维度直接加和；应按指标定义选择期末快照或时间加权平均等方法。
  - **非可加度量（Non-Additive）**：如独立访客数（Distinct Users / UV）、比率指标（CPA、CTR、转化率），不能直接相加子聚集标量。仅当分子与分母在目标粒度上均可加，且分区互不重叠、统计口径一致时，才使用：
    $$\text{Ratio}(S) = \frac{\sum_{i \in S} \text{Numerator}_i}{\text{nullif}\left(\sum_{i \in S} \text{Denominator}_i, 0\right)}$$
    涉及去重人数、存量等非可加组成量时，先按目标粒度重新计算组成量，再求比率。例如，同一访客跨日出现时不能将每日 UV 直接相加作为总转化率的分母；可由明细执行 `count(distinct user_id)`，或合并兼容的 HyperLogLog 状态进行近似去重。允许物化比率，但必须保留组成量、粒度及重聚规则，不能把物化值当成可加度量。
- 异构粗粒度数据（如仅按周提供的第三方数据）单独建立周事实表向上汇总对齐，**严禁人为将周总量均摊到每日**（杜绝捏造未测量细节）；周起始日不一致时严格阻断构建。

### 4. 显式声明输入依赖（Input Dependencies）与缺口留白

- 每个指标在目录中声明所需的原子列依赖（`num`, `den`），每个受众在配置中声明自身提供的数据列（`sends`）。
- 解析器（Resolver）比对依赖：支持的指标填入动态报表槽位（KPI 1 ~ KPI N）；缺少输入的指标自动隐藏，并在报表“Not shown”区域明确说明未显示原因（如“需要会话数据，但该客户未提供”）。
- 此举避免了在报表上渲染报错信息或虚假的零值，将确定性执行器的输入验证变成了透明的业务缺口披露，深度契合知识库“缺失不等于零、保留缺口”的准入原则。

### 5. 配置即版本化生产资产

- 配置文件直接影响计算逻辑与展示口径，应纳入 Git 版本控制与代码审查，并与数据实际字段建立自动化校验，避免存放在未版本化的 CRM 或散落状态中。

## What to preserve from the source

保留：

- LLM 在高维表格分析中会产生“看似合理但错误”的输出。
- Code Interpreter 不能自动解决所有复杂分析可靠性问题。
- Planner 只生成结构化规则，不直接分析评估数据。
- Engine 使用预置 Python / Pandas 确定性执行规则。
- Mapping File 将自然语言意图与 800+ 物理列解耦。
- Parent Agent 只在确定性结果之后进行解释和沟通。
- 单一事实表固定粒度与原子度量存储。
- 指标数学定义与多受众展示标签解耦。
- [推论] 比率按组成量的可加性与目标粒度汇总；不直接平均权重不同的比率，不一概禁止物化，非可加组成量按指标定义重算。
- 声明式输入依赖匹配与缺口显式披露（Not shown），不将缺失数据补为零或报错。
- 粗粒度数据禁止人为向下拆分摊平。
- 客户配置文件作为生产资产纳入版本控制与审查。

不保留为 AI Agent 默认：

- Microsoft Copilot Studio 作为默认平台选型。
- 原文的制造业成熟度评估字段和章节体系。
- `numeric_mean` / `text_summary` 作为 AI Agent 通用分析类型集合。
- Mapping File 的具体 SharePoint 托管方式。
- 特定媒体采买渠道（播客、广播）的私有字段体系与特定 BI 工具的槽位控制语法。

## AI Agent mapping

### Wiki

本页属于概念层，回答“什么时候必须把 LLM 推理与确定性数据分析隔离”。raw source 保留文章细节和平台实现；概念页保留可迁移的架构边界、多受众配置驱动语义层与数据聚合纪律。

### Skill

暂不升级为 skill。只有当 AI Agent 在本地项目中反复实现“自然语言 → 分析规约 → 确定性执行器 → LLM 解释”的数据分析链路，并形成稳定命令、schema、fixture 和失败处理后，才值得沉淀为具体开发 skill 或 reference。

### Memory

不进入 memory。本文没有新的用户偏好或环境事实；它是需要来源、局限和交叉链接的工程概念。

### Runtime / cron / MCP

不推广到 runtime、cron、MCP、wrapper 或 active prompt。任何 active-layer 采用都需要单独方案、项目验证和审批。

## Operating rules for future AI Agent workflows

- 结构化数据分析任务默认先问：哪些步骤必须由确定性代码产生事实？
- LLM 可以生成分析计划，但计划必须是结构化、可校验、可拒绝的。
- 执行器必须只执行结构化规则，并输出可追溯结果。
- 聚合计算比率指标时，执行器必须使用 `sum(num) / nullif(sum(den), 0)` 动态生成，严禁对明细比率求平均。
- 当数据源缺少计算指标所需的底层输入列时，Agent 解释层应显式说明数据缺失原因（留白与披露），严禁假定为零或臆测补全。
- 多受众或跨场景分析中，将业务用词与计算规则解耦为轻量配置，不为新受众克隆执行工作流或分析 prompt。
- 高维表格应通过语义映射层暴露给模型，而不是把全部列名直接塞进上下文。
- 模糊用户请求应进入澄清或 warning 状态，不应让模型猜测过滤条件。
- 报告层的自然语言解释必须能追溯到底层执行结果。
- 外部文章中的平台实现和数值规模只作为来源经验值，不能直接变成 AI Agent 标准。

## Relationship to existing concepts

- [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity) 关注计算之前的文档解析表示是否保住表头层级、单位、脚注与空值关系；若上游解析已将跨列表头压平或错配，确定性引擎只会稳定算出错误结果。
- [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk) 关注多轮委托式文档变换中的静默语义改写与整文件重写退化；本页与其共同要求用窄领域函数与确定性执行器替代宽泛自由改写。
- [llm-summary-identification-step](/concepts/llm-summary-identification-step) 关注摘要与定性分析前的可识别性检验与单调弱化审查；本页在定量语义层同样要求对缺失输入显式留白（`Not shown`），拒绝将未观测状态默认补零。
- [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 关注 typed schema、typed tools 和依赖注入；本页补充 typed schema 在数据分析链路中可以作为 Planner 与 Engine 的合同。
- [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop) 关注受限工具箱、候选生成和 evaluator 反馈；本页补充企业分析系统中可计算结果由确定性执行器承担，上游语义判断仍需验证。
- [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles) 关注自然语言到形式化产物的整体原则；本页提供一个面向结构化数据分析的具体架构模式。
- [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 关注生产 Agent 的评估层级；本页关注计算结果的可追溯性与上游语义标签的独立质量验证。

## Relations

- refines: [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)
- depends_on: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)
- related: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [llm-context-engineering-layer](/concepts/llm-context-engineering-layer), [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity), [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk), [llm-summary-identification-step](/concepts/llm-summary-identification-step)

