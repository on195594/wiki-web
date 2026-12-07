---
title: Deterministic Analytics and LLM Reasoning Boundary
created: 2026-05-25
updated: 2026-12-02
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
  - https://arxiv.org/html/2411.07763v2
  - https://arxiv.org/html/2607.06229v1
  - https://arxiv.org/html/2408.09174v2
  - https://www.vldb.org/pvldb/vol18/p4171-patel.pdf
  - https://vldb.org/cidrdb/papers/2025/p12-liu.pdf
  - https://pubmed.ncbi.nlm.nih.gov/623091/
  - https://arxiv.org/html/2301.09633v4
  - https://arxiv.org/html/2306.04746v3
  - https://www.researchgate.net/publication/3711076_Summarizability_in_OLAP_and_statistical_data_bases
  - https://arxiv.org/html/2611.29009v1
  - https://arxiv.org/pdf/cs/0701155
  - https://algo.inria.fr/flajolet/Publications/FlFuGaMe07.pdf
status: stable
description: 区分概率性语义判断与确定性数据分析，结合声明式语义算子、分类统计纠偏与 OLAP 可汇总条件约束落表复用与聚合边界，不把结构化标签当作已验证事实。
aliases:
  - deterministic-llm-boundary
  - 确定性分析与LLM推理边界
  - 概率语义分类与确定性聚合
volatility: medium
review_by: 2027-02-21
verified_at: 2026-11-02
---

# Deterministic Analytics and LLM Reasoning Boundary

## Summary

AI 分析系统应把概率性语义判断和确定性数据分析（确定性计算）分开：模型承担意图理解、生成结构化分析规约、有界语义分类与结果解释；按明确规则执行的列选择、列匹配、行过滤、连接、聚合、均值计算、数值计算、去重、抽样、文件解析和按格式文本抽取交由可复现的确定性代码承担。自由文本中的诉求归类不是按格式抽取，仍可能判断错误；落成强类型列并由 SQL 毫秒级汇总不会自动使标签成为已验证事实，也不能消除错分率不对等带来的统计偏误。

本页整合三类互补入口，并于 2026-11-30 增补企业级查询基准、声明式语义算子、分类统计纠偏与 OLAP 可汇总性原典（页面级 `verified_at: 2026-11-02` 不变）：

- **规约驱动确定性执行**（[towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22.md)）：**自然语言问题 → 语义映射与结构化分析规约 → 确定性执行器 → LLM 解释层**。
- **自由文本有界分类落表**（[motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/motherduck-jev-for-analytics-2026-09-29.md)、[motherduck-jev-analytics-use-cases-2026-10-06](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md)）：**规则初筛与含逃生标签候选集 → 概率性分类与置信度分流复核 → 确定性聚合与人工标注抽样纠偏**。
- **固定粒度与多受众语义层**（[towardsdatascience-report-100-clients-one-semantic-model-2026-11-05](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/towardsdatascience-report-100-clients-one-semantic-model-2026-11-05.md)）：**单一事实表固定粒度 + 指标公式与受众命名解耦 + 满足可加性与可汇总性前提的比率重聚 + 缺失输入缺口披露**。

章节路由：`Core pattern` · `自由文本的有界语义分类：概率性加工，确定性聚合` · `多模态对齐与多受众语义层的可汇总性契约` · `五维架构裁决矩阵` · `Relations`

## Core pattern

### 1. 高维模式解耦：模型生成规约，不直接裸读宽表

在 [towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/towardsdatascience-hybrid-ai-deterministic-analytics-2026-05-22.md) 的制造业评估案例中，原始表含 800+ 物理列与 160+ 自由文本字段。系统通过版本化映射表（Mapping File）把物理列映射到业务章节与语义类别；模型仅把用户问题编译为可检查的 `Selection_Rule` JSON，模糊输入返回告警或澄清，而不把宽表直接暴露进上下文自由推理。这衔接 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 与 [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)：强类型 schema 同时充当规划器与执行器之间的可拒绝合同。

企业级基准证实了宽表直接推理与单轮代码生成的脆性：

- **宽表模式链接与逻辑失配**：[Spider 2.0（Lei 等，ICLR 2025 Oral）](https://arxiv.org/html/2411.07763v2) 的 DAIL-SQL + GPT-4o 在 Spider 1.0 上执行准确率为 `86.6%`，在 Spider 2.0-lite 上为 `5.68%`、Spider 2.0-snow 上为 `2.20%`。另一个任务设置中，Spider-Agent + o1-preview 的工作流成功率为 `21.36%`；成功率与单条 SQL 的执行准确率不能混比。
- **原生语义函数与脚本执行缺口**：在含云数仓 AI 函数的 [Spider 2.0-AIFunc（Liu 等，2026）](https://arxiv.org/html/2607.06229v1) 上，错误分析在强模型均失败的抽样题中发现谓词/过滤与表列选择错误，两类可同时出现；不能把该错误分布当作所有请求的失败率。 [TableBench](https://arxiv.org/html/2408.09174v2) 显示在其 GPT-4-Turbo 程序生成设置中，脚本可执行率为 `78.67%`。Code Interpreter 不能自动替代语义映射层与预置确定性算子。

### 2. Deterministic engine owns filtering, aggregation, and extraction

**执行器按规约计算，不负责补证据。** 原案例的 Python/Pandas 引擎读取评估表、字段映射和选择规则，再做列匹配、过滤、均值计算或文本抽取；不得自行猜列或改写规则。

确定性执行器的数学根基来自 Edgar F. Codd（1970，[*CACM* 13(6) PDF](https://www.engineering.upenn.edu/~zives/03f/cis550/codd.pdf)、[IBM Research 记录](https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks)；1972，[*Relational Completeness* RJ987 PDF](https://www.inf.unibz.it/~franconi/teaching/2006/kbdb/Codd72a.pdf)）奠定的**关系代数与安全关系演算的表达能力等价（Codd 完备性定理）**。投影（$\pi$）、选择（$\sigma$）、连接（$\bowtie$）与集合运算具备严格闭包与无歧义语义，而 `SUM`、`AVG` 等聚集需要另行指定粒度、空值与分母；能否合并分区结果取决于具体聚集。

执行器遇到缺少必需列或规则冲突时须报错；合法查询返回零行时保留空结果，不得将其冒充零金额或系统故障；需要观测值的分析应明确报告证据不足，不能继续给出均值或业务结论。报告层的自然语言解释必须追溯至执行器输出，严禁把缺失数据包装成确定结论。这补充 [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop)、[document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity) 与 [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk)：若上游文档解析未做到结构保真（压平跨列表头、错配单位与脚注），或多轮改写已引入静默文档失真，确定性引擎只会稳定算出错误结果。

## 自由文本的有界语义分类：概率性加工，确定性聚合

### 1. 声明式语义算子与 MotherDuck 案例证据边界

[motherduck-jev-for-analytics-2026-09-29](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/motherduck-jev-for-analytics-2026-09-29.md) 与 [motherduck-jev-analytics-use-cases-2026-10-06](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/motherduck-jev-analytics-use-cases-2026-10-06.md) 演示了自由文本入表分工：可靠规则或格式解析能完成的抽取直接复用确定性代码；开放归纳新类别交由生成式模型；仅当同一语义判断反复发生、候选集可列举且包含**显式逃生标签**（如“未说明”“多云/无主平台”“仅顺带提及”，对应 [llm-summary-identification-step](/concepts/llm-summary-identification-step) 的 `insufficient_evidence`）时，才将文本分类落表（绑定 `choice`、置信度代理 `confidence` 及 `source_id / taxonomy_version / model_version`），后续过滤与聚合不再重复调用模型。

数据库系统已将该分工形式化为**声明式语义关系算子（Semantic Operators）**：

- **代理级联与单算子精度/召回保证**：[LOTUS（Patel 等，PVLDB 2025）](https://www.vldb.org/pvldb/vol18/p4171-patel.pdf) 定义了 `sem_filter`、`sem_map` 与 `sem_agg`，用轻量代理配合重要性抽样及多重检验校正学习双阈值，使单个 `sem_filter` 相对基准大模型神谕以至少 $1-\delta$ 概率满足精度 $\ge \gamma_p$ 与召回 $\ge \gamma_r$（原文 §7 注明尚未覆盖多算子串联的端到端误差复合）。
- **逻辑规约与物理选型解耦**：[Palimpzest（Liu 等，CIDR 2025）](https://vldb.org/cidrdb/papers/2025/p12-liu.pdf) 将声明式语义查询编译为物理计划并在成本、延迟与质量约束下寻优，避免把单一模型或固定阈值硬编码进业务查询。

引用 MotherDuck 厂商测试时须区分耗时、报价与标签质量（评估框架见 [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines) 与 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)）：

- **特定负载耗时与报价不可泛化**：十万行投诉分类 `82.2 秒`（一万行 `12.5 秒` 对比 `gpt-5-nano` `6 分 9 秒`，下游 SQL 聚合 `0.9 秒`）及另一短新闻基准每十万行报价（Jev `$0.50`、`gpt-5-nano` `$1.58`、`GPT-5.6 Terra` `$37.58`）属英文特定负载自报，不代表中文表现或含人工复核与重算的端到端成本。
- **一致率不是人工金标准准确率**：300 条样本上两大模型全量一致率为 `72.7%`（`218/300`）；Jev 在双模型共识子集上为 `90.4%`，再叠加置信度 `confidence >= 0.8` 筛剩 `161/300`（`53.7%`）后才为 `96.9%`。候选分数集中度并非已校准真实概率，低于示例阈值的记录应分流复核，阈值须在目标数据上验证；自动接受桶也须抽查，且 `prompt_jev()` 等外部接口采用前须核查数据合规政策。

### 2. 落表标签进入 SQL 聚合的四类误差与统计纠偏

设文本 $x$ 先经确定性初筛 $R(x) \in \{0,1\}$，命中者由分类器输出预测标签 $\hat{y}(x) \in \mathcal{Y}_{\text{biz}} \cup \{\texttt{escape}\}$ 与置信度分数 $c(x)$，按阈值 $\tau_{\text{conf}}$ 分流落表。下游 SQL 直接消费落表列时受四类误差影响：

1. **初筛漏召回（$\Pr(R(x)=0 \mid y \in \mathcal{Y}_{\text{biz}}) > 0$）**：过严关键词或正则在首阶段丢弃的真实样本无法被后续语义模型找回，造成聚合计数系统性低估。
2. **封闭候选集强迫归因**：缺少逃生标签时，无关或模糊文本被强制塞入业务枚举，虚增特定类别频数。
3. **条件一致率幸存者偏差（$\Pr(\hat{y} \ne y \mid R=1 \land c \ge \tau_{\text{conf}})$）**：多模型共识加高置信筛选无法消除同源语料训练模型的共同盲区。
4. **分类错分引发的流行率与回归渐近偏误**：记二元类别真实比例为 $p$，分类器灵敏度为 $\text{Se}$、特异度为 $\text{Sp}$。直接执行 `AVG(pred_label)` 得到的样本比例估计的是表观比例 $p_{\rm obs}=\text{Se}\,p+(1-\text{Sp})(1-p)$，而非直接估计 $p$；只有假阳性增加的比例与假阴性减少的比例抵消，二者才相等；按 [Rogan & Gladen（1978）](https://pubmed.ncbi.nlm.nih.gov/623091/)，在灵敏度和特异度已知、适用于同一目标总体且 $\text{Se} + \text{Sp} > 1$ 时，可反解真实比例。若两者也来自有限验证样本，代入值不保证无偏，应传播估计不确定性；分类校正也不能补回初筛漏掉的记录：
   $$\tilde{p}_{\text{RG}} = \frac{\hat{p} + \text{Sp} - 1}{\text{Se} + \text{Sp} - 1}$$
   [Egami 等（APSR 2023/2024，DSL）](https://arxiv.org/html/2306.04746v3) 给出一个反例：分类准确率达 `90%` 时，直接用预测做回归，名义 `95%` 区间的实际覆盖率仍可低至 `40%`，不是所有任务都固定损失这一比例。估计总体均值时，[Prediction-Powered Inference（Angelopoulos 等，*Science* 2023）](https://arxiv.org/html/2301.09633v4) 可用有代表性的随机人工标注样本估计真实值与预测的平均差，加回大样本预测均值。抽样概率不等时应按设计加权；回归参数不能直接套均值公式。

## 多模态对齐与多受众语义层的可汇总性契约

### 1. 多模态案例：共同实体对齐不替代输入真实性

[nature-rag-multi-agent-structural-health-monitoring-2026-10-15](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/nature-rag-multi-agent-structural-health-monitoring-2026-10-15.md) 的砌体宣礼塔概念验证将振动异常与静态巡检照片严重度映射到同一组物理结构区域后按显式算术融合，检索分支（信任边界见 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)）提供修缮规程约束解释而非独立损伤打分。核心边界是：**透明融合公式不能替概率性视觉输入证明真实性**；原文混现固定权重与自适应权重且缺乏独立同步损伤真值，不能据此声称融合算法已获外部验证（评估分层见 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)）。

### 2. OLAP 可汇总条件、Data Cube 聚集代数与缺口披露

[towardsdatascience-report-100-clients-one-semantic-model-2026-11-05](https://github.com/on195594/wiki/blob/d61e9e03845756865f01fefdd5cf7000115ed392/raw/articles/towardsdatascience-report-100-clients-one-semantic-model-2026-11-05.md)（直连返回 HTTP 403，仅存结构化二手摘要，客户规模属作者自报）展示了单事实表固定粒度、指标公式（`metrics.yaml`）与受众术语（`clients.yaml`）解耦及缺列显式留白（`Not shown`）的实践启发。结合多维数据库原典，确定性语义层须执行三项形式化守卫：

- **上卷前检查互斥、覆盖与类型兼容**：按 [Lenz & Shoshani（SSDBM 1997）](https://www.researchgate.net/publication/3711076_Summarizability_in_OLAP_and_statistical_data_bases)，二次上卷无失真须同时满足：（1）**维度划分互斥（Disjointness）**——多对多连接重数 $\mu > 1$ 会静默倍增 `SUM`（[GrainTraps 2026](https://arxiv.org/html/2611.29009v1) 在 BIRD 开发集核出 `4.2%` 的金标答案失真；训练集 `6.2%` 指触发明确扇出标记，不是同一损坏率的上界，连接前须预聚合至公共粒度）；（2）**完备性（Completeness）**——各子组须覆盖待汇总的全部事实；漏归类不能当零。周数据也不能反向还原真实逐日分布；（3）**可加性度量类型兼容**——区分完全可加**流量（Flow）**、禁跨时间求和的半可加**期末存量（Stock）**与非可加**单位率（Value-per-Unit）**。
- **Data Cube 聚集三分类与避开比率陷阱**：按 [Gray 等（*Data Cube*, 1997）](https://arxiv.org/pdf/cs/0701155)，聚集函数分为三类：（1）**分配型（Distributive）**如 `SUM`、`COUNT`：互斥分区的小计和行数都用 `SUM` 合并，不能再 `COUNT` 分区数；（2）**代数型（Algebraic）**如 `AVG`、CPA、ROAS、CVR 等比率，严禁对子分区明细比率求简单平均（避开比率陷阱：如两日各花费 `$1,000`、转化 `50` 与 `10` 次，日 CPA 简单平均 `$60` 偏离真实汇总 `$2,000 / 60 \approx $33.33`），必须传递组成二元组 `(sum_num, sum_den)` 并按 $\sum \text{num}_i / \text{nullif}(\sum \text{den}_i, 0)$ 求值；（3）**整体型（Holistic）**如 `MEDIAN` 与精确 `COUNT(DISTINCT user_id)` 无定长精确中间摘要——跨日独立访客严禁把日 UV 直接相加，精确值须回退明细或合并完整去重集合；允许近似时，可合并兼容的 [Flajolet 等（2007）HyperLogLog](https://algo.inria.fr/flajolet/Publications/FlFuGaMe07.pdf) 状态（$m$ 寄存器标准误约 $1.04/\sqrt{m}$）。
- **显式输入依赖与缺口披露**：解析器核对指标原子列依赖与受众提供列；缺失底层列时隐藏指标并在 `Not shown` 留白说明原因，严禁渲染报错或静默填零（对接 [llm-summary-identification-step](/concepts/llm-summary-identification-step)）。

## 五维架构裁决矩阵

将本页规则接入 Agent 数据分析工作流时（不绑定特定商业平台或托管表格式），逐层核查以下五项工程门禁：

| 门禁维度 | 形式化前置条件与计算不变量 | 典型越界失效模式 | 阻断或降级动作（关联知识页） |
| :--- | :--- | :--- | :--- |
| **1. 模式解耦与完备执行** | 宽表经版本化映射表收敛为受限规约 JSON，确定性计算交由满足关系代数闭包的执行器承担 | 模型裸读数百列宽表心算，或单次脚本静默吞掉缺列与类型错误 | 规约越界或意图模糊立即返回澄清告警，缺列显式失败（[typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)、[hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)、[constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop)） |
| **2. 固定粒度与防扇出** | 事实表锁定原子粒度，连接路径满足互斥映射（$\mu = 1$）且上游表头/单位结构保真 | 多对多连接扇出倍增 `SUM`，周数据人为均摊到日，或消费压平错配的失真解析表 | 连接前预聚合至公共粒度，核验文档结构保真与编辑 diff（[document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity)、[ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk)） |
| **3. 聚集代数与缺口留白** | 区分流量/存量/单位率与分配/代数/整体算子；代数比率传 `(sum_num, sum_den)`，精确去重查明细，近似去重可合并 HLL | 对日级比率求简单平均、跨期累加期末库存、相加日 UV，或把缺列静默补零 | 按组成量目标粒度重聚，缺失输入列转入 `Not shown` 缺口披露（[llm-summary-identification-step](/concepts/llm-summary-identification-step)） |
| **4. 受限语义算子** | 仅在规则不足且候选集可列举时启用，包含显式逃生标签并记录类别与模型版本 | 封闭枚举强迫无关文本归因，把置信度分数集中度或双模型共识一致率冒充全量准确率 | 低置信样本分流复核，高置信桶保持分层人工标注抽检并核算全周期重算成本（[production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)） |
| **5. 统计纠偏与融合溯源** | 落表分类用于总体比例或回归时配对正抽样概率人工金标做 Rogan-Gladen / PPI / DSL 纠偏；多模态按共同实体对齐 | 直接对含错分预测列跑 `AVG` 或回归致置信区间失真，或用透明公式掩盖概率输入误差 | 无金标校准时仅作探索性线索披露误差，拒绝未经纠偏的显著性断言（[production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)、[llm-context-engineering-layer](/concepts/llm-context-engineering-layer)） |

## Relations

- refines: [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)
- depends_on: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)
- related: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [llm-context-engineering-layer](/concepts/llm-context-engineering-layer), [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity), [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk), [llm-summary-identification-step](/concepts/llm-summary-identification-step)

