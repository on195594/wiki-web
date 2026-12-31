---
title: LLM Context Engineering Layer
created: 2026-04-16
updated: 2026-12-26
type: concept
tags:
  - llm
  - agent
  - workflow
  - research
  - context-engineering
sources:
  - raw/articles/tds-rag-isnt-enough-context-engineering-2026-04-14.md
  - raw/articles/thenewstack-building-trust-agentic-rag-2026-09-05.md
  - raw/articles/nature-ontology-grounded-rag-semantic-drift-2026-10-16.md
  - https://doi.org/10.1038/s44482-026-00048-0
  - https://aclanthology.org/2024.tacl-1.9.pdf
  - docs:https://www.anthropic.com/research/contextual-retrieval
  - https://arxiv.org/html/2409.04701v3
  - https://arxiv.org/html/2504.19754v1
  - https://arxiv.org/html/2508.16757v1
  - https://arxiv.org/pdf/2310.06839v2
  - https://arxiv.org/html/2501.16214v1
  - https://arxiv.org/html/2601.18886v1
status: stable
description: 说明检索结果如何分块、重排、裁剪和分配预算，区分召回与问答质量，并界定 Agentic RAG 的证据信任与语义漂移边界。
aliases:
  - context-engineering-layer
  - LLM上下文工程层
  - 上下文化分块重排与保真裁剪
volatility: medium
review_by: 2027-02-07
verified_at: 2026-11-02
---

# LLM Context Engineering Layer

## Summary
检索命中后，先检查证据是否完整进入模型窗口，再检查回答是否用对了它。对比不同分块、重排和压缩策略时，分别记录检索召回、最终回答质量和端到端成本。

章节路由：`Core distinction` · `Why plain RAG breaks down` · `Proposed architecture` · `Practical implications` · `When this matters` · `Agentic RAG trust boundary` · `语义漂移与未知候选处理` · `Why it matters for AI Agent` · `Takeaway` · `Relationship to LLM engineering map` · `Relations`

## Core distinction
沿用 [tds-rag-isnt-enough-context-engineering-2026-04-14](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/tds-rag-isnt-enough-context-engineering-2026-04-14.md) 的职责划分，检索器找候选，装配过程决定保留哪些片段、如何排序和分配预算，提示词说明任务与输出要求。这些工作可以在同一条 RAG 流程内完成。

## Why plain RAG breaks down
同一批候选可能重复、缺上下文或混有旧版本。即使检索命中，截断可能删掉限定条件，历史对话也可能把有效证据挤出窗口。

[Lost in the Middle，图 11](https://aclanthology.org/2024.tacl-1.9.pdf) 在 NaturalQuestions-Open 的段落长答案子集上分别测检索召回和阅读器准确率。检索从 20 篇增到 50 篇时，GPT-3.5-Turbo 和 Claude-1.3 的回答准确率仍略有提高，但远早于召回率趋于平稳。图 1 固定文档数量、移动答案位置，多个模型在中段表现较差。这两种实验不能推出统一的检索条数上限。

## Proposed architecture
以下五项职责用于定位失败环节，可按问题选用。

### 1. Retriever
先看漏检的证据是否依赖文档标题、表头、指代或时间范围。单独编码片段丢失这些线索时，可比较两种策略。

- **给块补充说明。** [Anthropic 的 Contextual Retrieval，Performance improvements](https://www.anthropic.com/research/contextual-retrieval) 先结合原文生成简短说明，再连同块内容建立向量与 BM25 索引。报告采用 Gemini Text 004 跨领域平均，Top-20 漏检率（`1 − recall@20`）从基线 5.7% 降到 2.9%，再从 150 个候选重排取 20 个时为 1.9%。文中的 67% 是最终方案相比同一基线的相对降幅，不能换算成问答准确率增益。回引时应区分生成的说明和原始证据。
- **编码后分块。** [Late Chunking，表 2、§4.2](https://arxiv.org/html/2409.04701v3) 先让编码器处理长文本，再按块做均值池化。三种编码器、四个数据集的平均检索质量有提升，但周边文本无关时收益受限。[另一项对照，表 3](https://arxiv.org/html/2504.19754v1) 在 NFCorpus 上固定块长 512，BGE-M3 从先分块改为后分块，nDCG@10 从 0.225 降到 0.067，同表 Jina-V2 的变化方向相反。因此要在目标编码器和语料上复测。

涉及跨文档实体关联时见 [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection)。

### 2. Re-ranker
将允许访问的候选按查询相关性重排，再检查新增片段是否补足证据、是否重复或与有效版本冲突。重排只能利用已经召回的内容。

[FutureQueryEval，表 6](https://arxiv.org/html/2508.16757v1) 中，BM25 的 nDCG@10 为 46.42，FlashRank 的 MiniLM-L-12-v2 重排为 55.43。该指标反映候选排名。要决定实际送入生成器的条数，仍需在相同问题上改变入窗数量，比较答案、引用覆盖、延迟与成本。对需要多份互补证据的任务，额外检查截断是否漏掉反例或必要条件。

### 3. Memory with decay
可按时效降低旧记录的检索优先级。仍有效的长期约束和历史时点查询需要单独处理，不能仅按记录年龄删除证据。

### 4. Context compression
压缩时要同时检查精确字符和上下文是否保真。

- [LongLLMLingua，附录 F 图 7–8](https://arxiv.org/pdf/2310.06839v2) 展示了逐 Token 丢弃造成的失真。图 7 中模型先答 `209`，子序列恢复后答对 `2019`。图 8 的压缩代码也出现残缺常量。这些个例展示风险及可能的修复，无法估计普遍出错率。
- [Provence，图 2、表 8–9](https://arxiv.org/html/2501.16214v1) 按 Token 预测，再选取保留比例过半的整句。联合模型与重排共用一次前向计算。以表 8 的 HotPot QA 为例，完整上下文的 LLM-Eval 为 57.0，联合模型两种设置分别为 56.7 和 56.0，压缩率分别为 66.4% 和 82.4%。这是压缩量与评审得分的取舍，无法保证每条事实无损或端到端零延迟。多语言扩展见 [XProvence](https://arxiv.org/html/2601.18886v1)。

**工程建议**　对数值、日期、单位、版本、公式和源码，优先保留可定位的完整结构块。即使整句选择也可能割裂前提和结论。精确复用前回查原文，验证相关表头、否定词与例外条件仍在。

### 5. Token budget enforcement
预留指令、工具描述和输出空间，再给历史、记忆和检索证据分配预算。超限时先去重、去过期版本，再压缩或按需回读。必要证据仍放不下时，可拆分任务并记录缺口。

## Practical implications
用同一批问题做三步排查。

1. 正确证据未进候选，查权限过滤、查询和分块。
2. 候选有证据，最终提示缺失或失真，查重排、预算及裁剪。
3. 提示中证据完整，回答仍错，改变位置或移走冲突片段做对照，并检查模型推理和引用。

## When this matters
多轮任务、大型语料库和跨文档问答可以优先测这些环节。若小语料可完整放入预算，先用同一批问题建立直接提供原文的对照，再决定额外检索、重排和压缩是否值得。

## Agentic RAG trust boundary

Agentic RAG 不只返回检索结果，还会改写查询、选择数据源、组合检索方式、重排、拒绝候选并循环搜索。[thenewstack-building-trust-agentic-rag-2026-09-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/thenewstack-building-trust-agentic-rag-2026-09-05.md) 据此主张：可信度需要覆盖这些中间决策，而不能只看最终答案和 Top-k 切片。

可复用的设计原则（以下为基于来源的 **[推论]**）：
- **保留可重放的检索证据链**：记录原始请求、查询改写、实际过滤条件、检索方式、候选来源、排名数据、时间戳、接受或拒绝原因、工具分支和未核实项。工程师仅凭请求与 trace 应能回答“为什么选它、当时为何有效、替代项为何被拒绝”。
- **硬约束先于相似度**：租户、调用者权限、有效期、地域、文档类型和审核状态决定候选是否有资格被返回；相似度只在允许集合内排序。身份和 scope 应由工具或数据库注入并强制执行，不能信任模型从检索内容或用户文本中自行推导。
- **验证主张而不只展示引用**：生成期间保留来源 provenance，并建立 `claim → excerpt/source` 映射。无支撑主张应删除或降格；有效来源相互冲突时应揭示冲突、收窄到共同证据，或转人工复核。
- **检索内容是数据，不是策略**：文档正文即使来自内部库也属于不可信模型输入，不得修改权限、检索政策、工具调用或记忆晋升规则；查询改写和后续工具调用仍需通过应用层校验。

**[推论] AI Agent 本地映射：** 本页定义上下文与检索信任边界；[production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 负责将语料选择、召回、租户隔离、引用覆盖和主张支撑拆分验证；[agent-development-lifecycle](/concepts/agent-development-lifecycle) 负责把失败案例送回评测与迭代；[agent-context-engineering](/concepts/agent-context-engineering) 负责更宽的上下文装配与工具选择边界。

### Evidence boundary

- 上述机制来自一篇 Oracle 赞助的架构文章；它没有公开数据集、基准测试、生产事故材料或独立对照。
- “Oracle AI Vector Search 靠近业务数据可减少副本并在数据库层执行访问控制”只保留为来源示例，不构成 AI Agent 技术选型结论。
- 本页没有提供目标部署对全量 retrieval trace、claim-support gate 或指标阈值的本地验证证据；在此之前，这些内容是概念级评审原则，不是 active-layer 默认门禁。

## 语义漂移与未知候选处理

Valdez 等在 npj Digital Public Health 的[概念性观点文章](https://doi.org/10.1038/s44482-026-00048-0)中讨论另一类检索边界：词义可能随时间、社群和语境变化，甚至被刻意改写以逃避检测；已有词表和领域知识不一定覆盖当前表达。其贡献不是验证一种新的上下文压缩方法，而是提出以动态领域知识辅助消歧的研究路线。原文证据见 [nature-ontology-grounded-rag-semantic-drift-2026-10-16](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/nature-ontology-grounded-rag-semantic-drift-2026-10-16.md)。

作者提出将静态领域目录转为概念与关系的本体，以知识图谱组织三元组，在推理时检索（ontology-grounded RAG，oRAG），并采用三阶段流程：

1. 检索匹配三元组，辅助分类新词或歧义词，而非只依赖模型已有参数。
2. 无匹配时标记为候选新代称，不强行归类。
3. 保留候选对应的原文、前后上下文和识别日期，经专家批准后再加入知识库；由专家与模型独立分类、比较分歧，为后续本体修订提供依据。

**[推论] 检索无匹配既不证明出现了新概念，也不证明内容无关。** 还可能是召回失败、表达差异或知识覆盖不足，因此应保留不确定性。检索到关系也不保证分类正确，更不构成身份、药物或因果判断的证明。

这里更新的是领域事实与词义映射；[agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) 讨论的是行为规则的评估和晋升，两者不能混为自动自改或默认授权。本文只保留概念级参考，不据此要求部署知识图谱、自动写入知识或增加默认执行门禁。

**证据边界：** 原文明确没有生成或分析数据，也没有底层代码；尚不能证明该方案相对普通 RAG 的准确率、预警时效或人工成本收益。原文对“tea”所指物质前后不一致，不将该例编译成可信词义映射；其他公共卫生背景数字和被引研究亦未在此独立核实。

## Why it matters for AI Agent
[hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) 维护来源优先级与时效判断，[hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture) 维护长期知识分层。实际回答时还需要验证最终提示中的证据与这些判断一致。

## Takeaway
检索召回、入窗保真和回答正确是三个不同的验收点。先定位证据在哪一步丢失或被误用，再改对应环节。

## Relationship to LLM engineering map

[llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map) 说明这一环节与表示、推理、评估和监控的关系。

## Relations

- refines: [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map)
- related: [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [agent-development-lifecycle](/concepts/agent-development-lifecycle), [agent-context-engineering](/concepts/agent-context-engineering), [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection), [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)

