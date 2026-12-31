---
title: AI Agent Document Fidelity Risk
created: 2026-05-17
updated: 2026-12-26
type: concept
tags:
  - agent
  - llm
  - workflow
  - research
  - risk-control
  - evaluation
  - verification
  - ai-coding
sources:
  - raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md
  - https://arxiv.org/abs/2604.15597
  - https://arxiv.org/html/2604.15597v1
  - https://www.microsoft.com/en-us/research/blog/further-notes-on-our-recent-research-on-ai-delegation-and-long-horizon-reliability/
  - https://github.com/microsoft/DELEGATE52
  - https://huggingface.co/datasets/microsoft/delegate52
  - https://www.researchgate.net/publication/43921655_Combinators_for_bidirectional_tree_transformations_A_linguistic_approach_to_the_view-update_problem
  - https://royalsocietypublishing.org/rspa/article/478/2264/20220156/56657/A-mathematical-foundation-to-support-bidirectional
status: stable
description: 用 DELEGATE-52 的重构得分、关键失败与删除占比区分多轮文档编辑风险，说明如何核查中间态、往返恢复和静默改写。
aliases:
  - document-fidelity-risk
  - 多轮文档保真风险
  - Agent文档静默改写防御
volatility: medium
review_by: 2027-02-21
verified_at: 2026-11-02
---

# AI Agent Document Fidelity Risk

## Summary

多轮文档编辑中，条目数没变，数字、归属和限定条件仍可能被改错。**保留每步差异，按原文核对关键字段。** [DELEGATE-52](https://arxiv.org/html/2604.15597v1)测量连续编辑后能恢复多少原始结构与内容。它不直接估算单次编辑丢掉的字数，也不衡量生产任务完成率。

## Core principle

分别检查两件事。正向编辑是否完成了任务？逆向操作后，原文中应当保留的信息能否恢复？只看最终结果，可能漏掉中间步骤的损坏，也可能让原封不动交回输入的操作得满分。

## Source-backed evidence

[Laban 等人的 DELEGATE-52 论文 v1，图 6、表 1–2](https://arxiv.org/html/2604.15597v1)评测 19 个模型。主实验每次往返包含正向编辑和逆向恢复两次交互，共 10 次往返。每次往返后，领域评估器把恢复文档与初始文档比较，得到重构得分 `RS@k`，其中 `k` 是已完成的交互次数。[官方仓库](https://github.com/microsoft/DELEGATE52)和[数据集说明](https://huggingface.co/datasets/microsoft/delegate52)区分完整实验的 52 个领域、310 个环境与可公开再分发的 48 个领域、234 个环境。

| 判断 | 原始证据与适用范围 |
| --- | --- |
| 哪些领域表现稳定？ | [表 2](https://arxiv.org/html/2604.15597v1)用 `RS@20 ≥ 98%` 定义领域就绪。Python 是唯一大多数模型达标的领域。总体得分最高的模型在 52 个领域中有 11 个达标。阈值只用于该实验。 |
| 一次大幅降分多常见？ | [表 9、附录 E 表 A2](https://arxiv.org/html/2604.15597v1)把**一次完整往返后比上次得分下降至少 10 个百分点**计为关键失败。以 GPT-5.4 为例，20 次交互内有 55.2% 的运行至少出现一次关键失败。另一个数字 80.9% 是关键失败造成的降分总量占所有降分总量的比例。两者分母分别是运行次数和累计降分，后者不扣除后续回升。 |
| 干扰文档的影响是否固定？ | [§4.5、表 7](https://arxiv.org/html/2604.15597v1)比较四个模型有无干扰文档时的表现。移除干扰后，20 次交互的得分均更高，但首次往返并非都变好。GPT-4.1 从 88.9 降至 88.1，表中数值与表注所称每轮均改善不一致。 |
| 提供通用工具能否避免退化？ | [§4.2、表 3–4](https://arxiv.org/html/2604.15597v1)的四个模型增加通用文件操作与代码执行后，最终得分平均低约 6 个百分点。工具调用增加了上下文开销，实验没有单独确定退化原因。 |

[微软研究院补充说明](https://www.microsoft.com/en-us/research/blog/further-notes-on-our-recent-research-on-ai-delegation-and-long-horizon-reliability/)把这些实验限定为长程压力测试。基础工具环境无法代表带有领域工具、中间校验或人工监督的生产系统。

## Mechanism

### 1. 委托式工作让审查天然变弱

用户把文档拆分、重排、改写、归档、代码编辑等知识工作交给模型时，往往没有时间或专业能力复查每一次修改。系统因此从“人类逐步确认”滑向“模型完成、用户信任”。

### 2. 多轮交互会放大微小失真

单轮得分难以判断后续会不会出现大幅降分。检索会带入无关文件的工作流，可对照有无这些文件时短程与长程的表现，记录首次明显失真的位置。

### 3. 前沿模型的错误更隐蔽

[图 7、附录 F 和图 A3](https://arxiv.org/html/2604.15597v1)使用两种统计口径。能按结构元素计数的 **38 个领域**中，作者把元素数减少对应的损失归为删除，剩余降分归为损坏。一些高分模型的降分主要归入后者。另按失败标签统计时，删除占全部已标注失败的 35%。这两种占比都不能推算模型每次编辑时改错内容的概率。

例如删掉一条账目又重复另一条，总条数不变。仅看计数无法确认原条目仍在。逐条比对标识、金额和归属是本页建议，论文未直接测量人类漏检率。

### 4. 通用工具不是安全边界

给 Agent 宽泛文件读写或通用代码执行能力，不等于让它可靠。[venturebeat-frontier-ai-document-fidelity-risk-2026-05-13](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md) 中作者将跨领域程序化处理困难与整文件重写作为解释；**[推论]** 整文件重写可能扩大损坏面，但不能把这一解释写成论文已经隔离验证的退化因果机制。

### 5. 形式化模型：双向往返定律（Round-Trip Lenses）与复合跳跃退化

1. **双向变换往返一致性（Bidirectional Lens Laws）**：在编程语言与视图更新理论中，J. Nathan Foster、Benjamin C. Pierce 等人（2007, *ACM TOPLAS*, *Combinators for Bidirectional Tree Transformations*, [ResearchGate PDF](https://www.researchgate.net/publication/43921655_Combinators_for_bidirectional_tree_transformations_A_linguistic_approach_to_the_view-update_problem)；[Royal Society Bidirectional Mappings](https://royalsocietypublishing.org/rspa/article/478/2264/20220156/56657/A-mathematical-foundation-to-support-bidirectional)）用正向映射 $\text{get}: S \to V$ 与逆向回写 $\text{put}: V \times S \to S$ 的**往返定律（Round-Tripping Laws：$\text{GetPut}$ 与 $\text{PutGet}$）**刻画无损结构变换。`[推论]` 这些定律可作为理解 DELEGATE-52“往返接力（Round-Trip Relay）”的类比，但来源未证明该评测是 Lens 理论的推广。其多步代理评测可表示为：令领域解析器为 $\pi: \mathcal{D} \to \mathcal{R}$，每轮正向编辑 $T_k$ 配对独立新会话中尝试恢复原文的操作 $U_k$；$U_k$ 不是已证明存在的数学逆函数。经过 $m$ 对往返（$2m$ 步交互）后的文档保真度定义为解析表示的相似度：
   $$\text{Fidelity}_{2m}(D_0) = \text{Sim}\!\left(\pi(D_0),\; \pi\!\left((U_m \circ T_m \circ \dots \circ U_1 \circ T_1)(D_0)\right)\right) \in [0, 1]$$
   当正向拆分与逆向合并由不同会话独立执行时，可检查 $U_k(T_k(D)) \approx D$ 是否成立；结果仍受解析器与相似度覆盖范围限制。相互抵消的错误或解析器未捕获的语义变化可能逃过检查，往返通过也不证明中间步骤正确。
2. **区分逐步变化与突然降分**。可以逐轮记录重构得分及相邻两次的差值。净变化会抵消中途的回升和下降，累计降分则只统计下降。表 A2 的关键失败占比采用后者。不能由这个占比推导逐步固定的损耗率，或假定剩余保真度只会下降。

## Reusable pattern

把长链路文档任务改造成可审计工作流：

1. **短步骤**：把 20 步长任务拆成可单独检查的小任务。
2. **差异检查**：每步保留输入、输出、diff、日志或结构化变更摘要。
3. **可逆任务**：能设计逆向操作的地方，用 round-trip / 往返接力检验内容保真。
4. **受限工具**：用领域专用函数替代宽泛文件读写，例如“移动 ledger 条目”而不是“让模型重写 ledger 文件”。
5. **中间态审计**：人工审查应出现在关键中间节点，而不是只看最终结果。
6. **噪声隔离**：RAG/上下文检索要评估多步工作流中的长期影响，不只看单轮 retrieval 分数。

## AI Agent mapping

### Wiki

本页属于概念层：记录一种跨任务可复用的 Agent 风险模型。原文和抽取结果保存在 [venturebeat-frontier-ai-document-fidelity-risk-2026-05-13](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/venturebeat-frontier-ai-document-fidelity-risk-2026-05-13.md)。

### Skills

本页暂不直接授权修改 active skills。若后续在 AI Agent 的代码改写、wiki 入库、文章转写或多 agent 协作中多次遇到内容保真问题，可以把本页原则升级为对应 skill 的 reference 或 checklist。

### Runtime / tools

不要据此禁止 Agent 或多轮工作流。更合适的本地落点是：

- 对真实文件写入任务保留 read-back 和 diff 证据。
- 对长文档变换任务保留原文、清洗输入、输出和校验记录。
- 对工具权限采用窄工具、typed result 和 explicit dependency。
- 对 RAG/context-heavy 任务做多步验证，而不是只测单轮检索。

## Relationship to existing concepts

- [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity) 解释解析阶段的章节、表头及数值关系丢失；本页讨论其后的多轮编辑失真，两者分别需要检查输入表示与变换过程。
- [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 说明生产 Agent 要评估检索、生成、工具行为和运营指标；本页补充“文档内容保真”这一长链路风险维度。
- [agent-self-validation-loops](/concepts/agent-self-validation-loops) 说明单个任务如何形成目标-反馈-迭代闭环；本页强调验证目标必须覆盖文档内容是否被悄悄改写。
- [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 说明用 typed schema 和窄工具降低接口不确定性；本页说明如何在具体工作流中检验工具使用对内容保真的影响。
- [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) 说明把过滤、聚合与格式抽取交给确定性执行器、仅让模型承担规约与解释；本页进一步说明在多轮文档变换中，通用代码执行或整文件重写仍可能引入静默改写，需改用受限领域函数与可逆往返校验。
- [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles) 说明自然语言任务要转成形式化产物和验证闭环；本页提供了可逆任务和往返评估的具体评估思路。

## What to preserve, what not to preserve

保留：

- 多轮委托式工作中的文档保真风险。
- 条目数不变仍有可能改错内容的失败模式。
- DELEGATE-52 的 round-trip relay / 可逆任务评估方法。
- 上面的数量级 benchmark，且必须标注为来源实验结果。
- 短步骤、受限工具、中间态审计和多步 RAG 评估这些本地可迁移原则。

不保留为长期规则：

- 具体模型排名或版本优劣。
- “所有 Agent 都不可靠”这类过度泛化。
- 把 DELEGATE-52 数字硬编码成 AI Agent 阈值。
- 只因这篇文章就修改 runtime、cron、MCP、gateway 或 active skill。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [agent-self-validation-loops](/concepts/agent-self-validation-loops)
- depends_on: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)
- related: [document-parsing-structural-fidelity](/concepts/document-parsing-structural-fidelity), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [llm-summary-identification-step](/concepts/llm-summary-identification-step), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)

