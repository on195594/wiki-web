---
title: Production Agent Evaluation Baselines
created: 2026-07-31
updated: 2026-12-26
type: concept
tags:
  - agent
  - evaluation
  - validation
  - monitoring
  - optimization
sources:
  - raw/articles/towardsdatascience-production-ai-agent-evaluation-harness-2026-05-13.md
  - raw/articles/kdnuggets-llm-latency-inference-cost-2026-07-18.md
  - raw/articles/langchain-model-router-in-harness-2026-10-01.md
  - queries/wiki-cross-source-evidence-navigation-benchmark.md
  - concepts/hermes-knowledge-freshness-and-claim-evidence.md
  - https://lakens.github.io/statistical_inferences/09-equivalencetest.html
  - https://research.tue.nl/files/80918653/lakeequi2017.pdf
  - https://arxiv.org/html/2610.34817v2
  - docs:https://code.claude.com/docs/en/prompt-caching
  - https://platform.claude.com/docs/en/build-with-claude/prompt-caching
  - https://www.langchain.com/blog/how-to-build-a-model-router-in-the-harness
status: stable
description: 定义生产 Agent 的延迟、成本和缓存观测口径，区分非劣效与等效检验，按同一观察周期核算每次正确回答的摊销成本。
aliases:
  - agent-production-baselines
  - llm-latency-cost-baselines
  - 生产Agent延迟与成本基线
  - 非劣效检验与摊销成本观测
volatility: medium
review_by: 2027-02-14
verified_at: 2026-11-02
---

# Production Agent Evaluation Baselines

## Summary

先定任务、时间窗和成功标准，再逐段测延迟，按任务汇总模型、工具、重试与维护成本。比较路由策略时，先看质量退化能否控制在预设范围内，再比较典型请求和慢请求的延迟、总费用及每次正确回答的成本。

本页补充 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 的生产观测层。

## Latency and cost baseline

优化前应先记录能够定位瓶颈的统一基线，而不是只看平均端到端耗时：

- Queue time：请求进入系统后等待处理的时间。
- TTFT：用户看到首个流式 Token 前的等待时间。
- Inter-token latency：首 Token 后的生成节奏。
- End-to-end P50/P95/P99：典型、尾部和极端请求的完整耗时。
- Input/output Token：上下文与生成长度的成本和延迟负担。
- LLM calls per task：一项任务经过多少次串行或并行模型调用。
- Cache-hit rate：本页采用前缀 Token 命中率，分子为期内缓存读取 Token 总数，分母为同期输入 Token 总数。按 [Anthropic API 的 Tracking cache performance](https://platform.claude.com/docs/en/build-with-claude/prompt-caching)，分母为 `input_tokens`、`cache_creation_input_tokens` 与 `cache_read_input_tokens` 之和。其他接口若已含缓存量就不重复相加。读写比 `read / create` 另计，分母为零时比值未定义。响应、检索和工具结果缓存另看（[agent-resource-optimization](/concepts/agent-resource-optimization)）。
- Tool/retrieval latency：模型以外的工具调用和检索耗时。
- Cost per Query / Cost per Correct Answer：模型、工具和基础设施的单任务总成本及按正确回答折算的成本；若架构包含离线知识编译或增量更新（参见 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)），应分开报告查询期成本与编译维护摊销成本。

诊断顺序应从链路分解开始：高 TTFT 不等于模型生成慢，可能来自排队、长提示词或检索；端到端耗时高也可能来自串行工具、provider 等待或发送链路。没有分段基线时，不应直接把问题归因于模型大小、Gemini、GPU 或某一提取器。

## Control-layer boundary

- 应用层可调整上下文、输出长度、并行度、路由和重试。排查缓存时，先分清请求配置错误和响应计量错误。[Silent and Costly v2 表 II](https://arxiv.org/html/2610.34817v2) 收集的 120 个集成缺陷中，97 个影响请求，23 个出在使用量读取侧。后者可能让实际命中显示成零。分母是收集到的缺陷，无法据此估计生产请求的缓存失效率。[Claude Code 的 Check cache performance](https://code.claude.com/docs/en/prompt-caching) 给出了分别查看写入量与读取量的实例。
- 托管 provider 内部层：GPU 调度、服务端 KV-cache 显存布局、FlashAttention、张量/流水线并行、连续批处理和推测解码。使用托管 API 时，这些只作为解释和选型知识，不进入 AI Agent 日常执行清单。
- 自托管推理项目：只有项目实际控制 serving stack 时，才把量化、批处理、KV-cache 和并行策略转成项目级基准测试。

模型路由、provider fallback、admission control、语义缓存和调用合并不是默认优化。只有真实链路出现重复的成本、延迟或可用性问题时，才在所属项目做窄试验；provider fallback 首先解决可用性，不能预设它会降低成本或延迟。

## 知识库跨源证据导航评测方案（待执行）

这里待执行的是自由检索端到端评测。[wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark) 第 3、5、7 节分别维护静态可达性、固定证据包重复问答与自由检索评测。评估生产成本时须记录实际读取范围、调用与耗时。一跳文件体积不能代表回答成本，引用重合也不能代替正确性检查。

## 模型路由的结果与成本口径

[LangChain 的 Open SWE 实验（The experiment）](https://www.langchain.com/blog/how-to-build-a-model-router-in-the-harness) 用各组会话中产生已合并 PR 的比例作为质量代理，成本也按会话计算。它没有衡量每个 PR 的返工量或完整代码质量。路由机制、实测结果与提前结束的另一轮试验见 [agent-resource-optimization](/concepts/agent-resource-optimization)。

### 非劣效/等效检验（TOST）、重尾成本偏离与离线编译摊销公式

**先选检验目标。** 设质量分越高越好，$\Delta=\mu_{\text{new}}-\mu_{\text{base}}$。在看结果前确定可容忍的差异和检验水平 $\alpha$。零差异检验未显著，不能据此认定质量相近。[Lakens 2017，Testing for Equivalence 与图 1](https://research.tue.nl/files/80918653/lakeequi2017.pdf) 展示了差异检验和等效检验可能给出的不同结论。[作者教材第 9 章开头与 §9.6](https://lakens.github.io/statistical_inferences/09-equivalencetest.html) 区分单侧非劣效与双单侧等效检验。

| 要支持的主张 | 预设界值与区间判据 |
| --- | --- |
| 非劣效 | 给定可容忍退化量 $\delta>0$，只检验 $H_0:\Delta\le -\delta$。单侧 $1-\alpha$ 置信下限严格高于 $-\delta$ 时支持非劣效。 |
| 等效（TOST） | 预设下界 $L$ 和上界 $U$。分别以 $\alpha$ 水平排除 $\Delta\le L$ 和 $\Delta\ge U$。用对应等尾区间表述时，双侧 $1-2\alpha$ 置信区间须完全落在 $(L,U)$ 内。 |

**[推论]** 同题跑两版要保留配对关系，共用文档的题目需考虑聚类。按会话分流的试验须根据实际分组和相关性估计区间，不能凭会话数相同配对。见 [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)。

**重尾成本。** 中位数描述典型任务，期内总账单由所有任务的实际费用相加得到。即使典型任务更便宜，少量昂贵重试或升级也可能让均值反升。比较时同时列出任务量、总额、算术均值和尾部分位数，注明是否包括失败、回退和人工复核。

**[推论] 按正确回答摊销。** 设同一周期内有 $N$ 次查询，$C_i$ 为第 $i$ 次查询的在线成本。只在本组承担的离线编译、维护与评测开销未计入 $C_i$ 时另行相加。若全部查询都有判定，正确数为 $S>0$，则

$$C_{\text{amort}}=\frac{\sum_{i=1}^{N}C_i+C_{\text{compile}}+C_{\text{maint}}+C_{\text{eval}}}{S}.$$

失败查询的成本仍留在分子。$S=0$ 时报告总成本和零次成功，单位成本未定义。若只有抽检结果，先说明抽样覆盖和 [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration) 的校准条件。用 $N\hat\theta$ 估算正确数时应说明不确定性，缺失标签不能按失败或成功填补。

## Directional benchmarks from the source

[towardsdatascience-production-ai-agent-evaluation-harness-2026-05-13](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/towardsdatascience-production-ai-agent-evaluation-harness-2026-05-13.md) 提供了检索、回答、工具和运行指标的示例目标。**[推论]** 为本地任务定目标时，先固定流量构成、分母和计时起止点。例如，互动问答可看用户等到首字的时间，后台分析任务可看按时交付率。高代价错误须单独统计，不能被大量简单任务的平均分掩盖。

## Source-backed cautionary claims

- [kdnuggets-llm-latency-inference-cost-2026-07-18](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/kdnuggets-llm-latency-inference-cost-2026-07-18.md) 是实践清单。缓存、批处理和路由的收益需要在代表性流量上复测。
- 工具集、任务难度或链路长度变化时，按新旧分组检查成功率与成本。若生成和裁判共用模型，按 [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration) 抽查误判，避免把可能的偏好写成必然的分数膨胀。

## AI Agent mapping

- Wiki 保存指标定义与可比条件。项目按自身任务、风险和服务目标确定阈值。
- Active workflow：本页不授权修改 provider 路由、缓存、runtime、cron、MCP、gateway、wrapper、skills 或 memory。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- depends_on: [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)
- related: [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark), [agent-resource-optimization](/concepts/agent-resource-optimization), [agent-evaluation-rubric-calibration](/concepts/agent-evaluation-rubric-calibration), [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)

