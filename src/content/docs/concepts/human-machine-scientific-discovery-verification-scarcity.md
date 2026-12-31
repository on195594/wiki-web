---
title: Human-Machine Scientific Discovery and Verification Scarcity
created: 2026-08-18
updated: 2026-12-26
type: concept
tags:
  - agent
  - research
  - workflow
  - evaluation
  - verification
  - decision
sources:
  - raw/articles/towardsdatascience-mathematical-experiments-human-machine-teaming-2026-08-15.md
  - https://arxiv.org/abs/2607.27197
  - https://arxiv.org/abs/2607.28785
  - https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/
  - https://openai.com/index/model-disproves-discrete-geometry-conjecture/
  - docs:https://arxiv.org/pdf/2609.19644
  - https://arxiv.org/html/2609.19644v1
  - https://lawrencecpaulson.github.io/2022/01/05/LCF.html
  - https://arxiv.org/abs/1501.02155
  - https://pages.ucsd.edu/~cmckenzie/Rosenthal1979PsychBulletin.pdf
  - https://www.nature.com/articles/s42256-026-01321-w
status: stable
description: 区分 de Bruijn 准则与 LCF 架构，结合 Flyspeck 形式化规约边界、Rosenthal 抽屉问题和 EVA
  的计算指标与功能实测案例，以分层验证、范围化负面结果和人类评审约束科学知识准入。
aliases:
  - verification-scarcity
  - abundant-experiments-scarce-review
  - human-machine-mathematical-discovery
  - 人机科学发现与验证稀缺
  - 候选丰沛时代的分层验证准入
volatility: low
review_by: 2027-10-31
verified_at: 2026-11-02
---

# Human-Machine Scientific Discovery and Verification Scarcity

## Summary

当模型、并行 Agent 和符号工具使候选假设、程序、反例与证明草稿的生成成本下降后，瓶颈会从“能否产生另一个候选”迁移到“验证覆盖是否完整、结果是否新颖、失败是否可复用、专家是否理解并愿意承担判断”。

这不是“AI 已经自动化科学发现”的结论，而是一条更窄的工作原则：**实验产量增加不会自动增加可信知识；验证器、形式化工具和同行评审各自只覆盖不同的证明义务。**

原有数学案例来自 Sean Moran 的个人实验 [towardsdatascience-mathematical-experiments-human-machine-teaming-2026-08-15](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/towardsdatascience-mathematical-experiments-human-machine-teaming-2026-08-15.md)：原文不是同行评审研究，其 Hadamard 搜索范围和四平衡点 Maxwell 候选均保留为作者自述，不能升级为数学事实。下文另以 ScientistTwo 预印本提供机器学习研究闭环的实证案例，同样区分作者报告与独立验证。

章节路由：`Core distinction: abundance is not acceptance` · `Verification is a coverage lattice, not one score` · `Negative results are bounded knowledge assets` · `Status ledger before narrative confidence` · `Human role moves upstream and downstream` · `Skill formation and reviewer supply` · `Knowledge infrastructure implications` · `Empirical case: ScientistTwo and the cost of closing the loop` · `EVA：基准、结构相似度与功能验证` · `Evidence boundary` · `Layer routing` · `Relations`

## Core distinction: abundance is not acceptance

人机协作可以显著降低以下成本：

- 并行生成候选路线；
- 把猜想转成小规模精确计算；
- 用确定性程序快速证伪；
- 对同一论证进行多表示重写；
- 让 fresh-context critic 攻击局部薄弱点；
- 把可形式化部分交给证明助手；
- 记录失败分支和未决义务。

但这些能力不会自动完成：

- 完整证明链的覆盖；
- 文献优先权和真正原创性的确认；
- 领域意义与问题价值判断；
- 对隐藏假设、翻译桥梁和形式化边界的专家审查；
- 人机贡献、依赖链和责任的归属；
- 将候选结果编译成共同体可理解、可检索的知识。

因此应把“研究产物生成成功”和“知识准入”建模为两个不同状态。

## Verification is a coverage lattice, not one score

文章中的两个数学案例揭示了不同验证器的覆盖范围。

### Complete deterministic certificate

验收一个 668 阶 Hadamard 候选时，先确认矩阵是 `668 × 668` 且各项都是 `+1` 或 `−1`，再用精确整数运算检查 `H × Hᵀ = 668I`。仅检查乘积会漏掉非法元素。

这种门禁适合：

- 有限候选；
- 完整可计算谓词；
- 精确算术；
- 可重复执行；
- 失败能定位到具体违反项。

它不能证明搜索空间已经穷尽，也不能从“未找到”推出“不存在”。

### Partial formal certificate

对涵盖任意三角形、任意正电荷和任意正指数的 Maxwell 候选，Lean 只检查已经编码的代数核心。即使形式化片段通过，也不能自动覆盖：

- 从物理问题到数学表示的翻译；
- 几何、分析和拓扑之间的桥梁；
- 量词、退化情况和边界条件；
- 被遗漏但未进入形式系统的假设；
- 结果是否已经存在于文献中。

**可复用规则：验证器只能证明其合同所表达的义务，不能替代未编码的证明桥梁。**

#### 理论锚点：候选核验、de Bruijn 准则与规约翻译边界

1. **有限候选的确定性核验**。对 $n$ 阶候选，直接计算上述乘积需要 $\mathcal{O}(n^3)$ 次整数算术操作。候选空间大、检验单个候选相对容易，不能据此断言所有构造算法都需要指数时间。
2. **de Bruijn 准则与 LCF 架构并不相同**：Lawrence C. Paulson（2022，[The de Bruijn criterion vs the LCF architecture](https://lawrencecpaulson.github.io/2022/01/05/LCF.html)）区分两种信任边界：de Bruijn 准则要求可由独立检查器核验的证明对象；LCF 架构则通过抽象定理类型，使定理只能经可信推理规则构造，并不要求实际导出低层证明对象。不能把 HOL Light、Rocq 与 Lean 一概描述为相同的“证明项类型检查”实现。
3. **形式化规约边界**：Thomas Hales 等人的开普勒猜想形式化证明（Flyspeck，2017 年论文，[arXiv:1501.02155](https://arxiv.org/abs/1501.02155)）可用于理解大型形式化的验证边界。形式推导 $\Gamma_{\text{formal}} \vdash \phi_{\text{formal}}$ 的可信性以所用逻辑、假设和可信计算基正确为条件；它不自动证明形式命题忠实表达了领域原问题。本页将这一边界迁移至 Maxwell 案例是工程解释，而非 Flyspeck 对该案例的验证：若只有代数核心进入 Lean，其他几何、分析与量词桥梁仍停留在非形式草稿中，内核通过不能推出整条物理/数学定理已被验证。

### Independent expert review

专家评审负责检查形式化与计算之外的内容：问题表述是否正确、论证链是否完整、概念翻译是否有效、反例空间是否充分、结果是否新颖且重要。专家判断仍可能出错，因此它不是绝对权威，但它覆盖的义务不能由一次程序通过代替。

[推论] 对一般 Agent 工作流，可把验证证据写成覆盖向量，而不是单一 `passed=true`：

```text
claim_scope
input_coverage
deterministic_checks
formalized_obligations
unformalized_bridges
counterexample_search
prior_art_status
independent_review_status
known_failures
```

这只是知识表示建议，不是新的 AI Agent 默认 schema。

## Negative results are bounded knowledge assets

“失败”只有在范围明确时才具有长期价值。Hadamard 案例的可迁移价值不在于作者没有找到矩阵，而在于他报告了已排除区域、失败构造族、无效的非存在性工具、校准检查和仍未解决的问题。

可复用的负面记录至少应说明：

- 检验的精确命题或搜索区域；
- 使用的构造族、约束与对称性；
- 执行的验证器和版本；
- 失败意味着候选错误、路线不适用，还是预算耗尽；
- 哪些空间从未被搜索；
- 哪些结论明确不能推出；
- 下一步需要新算力、新数据，还是新结构/前提。

未界定范围的“我们试过了”不是知识；有可重放边界的证伪和失败分支可以防止重复劳动。

**统计与认识论基础：Rosenthal 抽屉问题（File Drawer Problem）与搜索空间剪枝**。心理统计学家 Robert Rosenthal（1979, *Psychological Bulletin*, *The "File Drawer Problem" and Tolerance for Null Results*, [UCSD PDF](https://pages.ucsd.edu/~cmckenzie/Rosenthal1979PsychBulletin.pdf)）揭示：当大量零结果或失败实验被锁进未公开的“档案抽屉”，仅显著正结果进入可见文献时，外部观察者对真实效应与方法成功率的估计会产生严重选择性偏倚（假设检验在 $\alpha = 0.05$ 下，20 次独立无效尝试平均即会凭运气产生 1 次假阳性）。在多智能体高通量科研中，若不将失败分支结构化入账为四元组 $\mathcal{N}_k = (\mathcal{S}_k^{\text{region}}, \mathcal{C}_k^{\text{sym}}, \mathcal{V}_k^{\text{ver}}, \text{Reason}_k)$，不仅会导致后续 Agent 反复重跑同一死胡同（浪费算力预算），若还对大量候选反复做未经多重比较校正的显著性检验，则会增加虚假发现风险。应区分统计零结果、确定性反例与预算耗尽；没有找到候选本身不是已证伪整个搜索区域。

## Status ledger before narrative confidence

高通量研究循环应让每个主张携带显式状态，而不是让流畅论述替代证据。最小状态可以区分：

- `candidate`：模型或人提出，尚未通过目标门禁；
- `falsified`：在声明范围内被确定性反例或检查否定；
- `finite-verified`：指定有限实例通过完整检查；
- `partially-formalized`：部分义务进入形式系统并通过；
- `expert-reviewed`：独立领域专家检查了完整主张；
- `novelty-checked`：完成了足以支持当前优先权判断的文献审查；
- `accepted`：满足目标共同体约定的证据与发布门槛。

状态之间不是自动晋级关系。例如，`partially-formalized` 不能隐式升级成 `expert-reviewed` 或 `accepted`。

## Human role moves upstream and downstream

当候选生成变便宜，人类工作的稀缺部分会集中在：

- 选择值得研究的问题；
- 提出或识别有解释力的新前提；
- 设计覆盖真实主张的验证器；
- 判断局部结果是否改变整体理论地图；
- 消化、重构并解释机器生成的论证；
- 发现未形式化桥梁和不恰当外推；
- 分配有限的同行评审注意力；
- 对贡献、错误和发布承担责任。

原文借用“归纳—演绎—溯因”解释这种分工，但该部分来自一篇 position paper，不应固化成“LLM 无法溯因”的能力定理。更稳妥的保留方式是：**没有明确评价函数或现成框架时，扩大搜索并不等于提出了正确的新问题结构。**

## Skill formation and reviewer supply

模型可通过多表示解释帮助非专家形成 working literacy，但“能够跟随解释”不等于“能够独立重构、证伪和评审”。这与 [ai-assistance-cognitive-substitution-and-skill-formation](/concepts/ai-assistance-cognitive-substitution-and-skill-formation) 的撤除辅助与贡献测试一致。

数学研究还增加了一个制度层风险：初级文献工作、简单引理和首次证明既是产出，也是培养未来研究者与审稿人的训练。如果这些阶段被完全替代，短期吞吐增加可能伴随长期评审供给下降。

该风险目前是合理担忧而非已证实因果结论。适合保留的检查问题是：

- 撤除 AI 后，研究者能否重构核心论证？
- 能否指出最薄弱的桥梁并设计证伪条件？
- 能否区分自身判断、模型建议和确定性证据？
- 工作流是在提供支架，还是跳过形成专业判断的过程？

## Knowledge infrastructure implications

当候选主张增长快于同行评审能力时，仅保存聊天记录或 PDF 会造成重复工作和错误扩散。长期知识对象更适合包含：

- 规范化主张与显式假设；
- 状态、日期和 novelty 边界；
- 依赖的定义、引理与外部结果；
- 精确计算范围和形式化覆盖；
- 人机贡献与 artifact provenance；
- 已知反例、攻击、失败分支和开放义务；
- 面向专家与普通读者的不同解释层。

这与 [agent-research-evidence-gate](/concepts/agent-research-evidence-gate) 的“证据达标后再综合”、[agent-self-validation-loops](/concepts/agent-self-validation-loops) 的“目标—反馈—迭代—停止”、[constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop) 的“受限候选空间加客观 evaluator”互补。本页只负责**科学候选丰沛后，知识准入与评审注意力变得稀缺**这一层，不复制这些页面的工程规则。

## Empirical case: ScientistTwo and the cost of closing the loop

[Nam 等人的 ScientistTwo 预印本 v1](https://arxiv.org/html/2609.19644v1)研究给定已有论文的问题与代码后，系统能否提出改进。系统先在子集上筛选方案，再做完整实验、消融和模拟评审，并按评审意见追加实验（§3）。选题已由输入限定。

读这项结果时，先区分**全部问题、成功案例和接受人工评审的子集**。

| 要回答的问题 | 原文的统计范围与结果 |
| --- | --- |
| 多少问题做出了改进？ | [表 3–4](https://arxiv.org/html/2609.19644v1)中，107 个问题有 86 个成功（80.4%）。**仅在这 86 个成功案例中**，相对人类基线的提升均值为 25.2%，中位数为 7.7%。不能把均值当成随机选一个问题的预期增益。 |
| 生成稿件能否通过模拟评审？ | [§3.5、§4 Common Setup 和表 2](https://arxiv.org/html/2609.19644v1)中，86 篇生成稿件的模拟接受率分别为 91.9% 和 72.1%。前者来自参与改稿的 ScholarPeer，后者来自开发时未用的 Stanford Agentic Reviewer。两者都不代表真实会议录用率。 |
| 人工比较与成本覆盖哪些任务？ | [表 3、表 10 和图 11](https://arxiv.org/html/2609.19644v1)中，NeurIPS 来源的 38 个问题有 33 个成功。9 位评审者对这 33 篇稿件与人类论文的总体相对偏好均分为 3.0/5，恰为量表中点。成本分析也只覆盖 33 个 NeurIPS 来源问题，平均每项约 2.5 天、3,765 美元，含模型调用和虚拟机。 |

**审查建议**。把失败任务留在成功率的分母里，另报成功后的增益分布。记录评审器是否参与迭代，说明人工抽查和成本统计涵盖哪些任务。此处核对的是论文正文和原表，未独立复现实验或重算单篇论文增益。

## EVA：基准、结构相似度与功能验证

[Huang 等，Nature Machine Intelligence（2026-11-27）](https://www.nature.com/articles/s42256-026-01321-w) 对长上下文 RNA 模型 EVA 报告了三类结果，各自支持不同的主张：

- **基准表现**：在 9 项既有基准中有 7 项达到作者报告的当时最佳水平。结论限于论文比较的任务、指标和基线。
- **结构相似度**：生成序列的二级结构特征分布与天然 RNA 的 KL 散度，不到此前开源生成器的十分之一。它衡量分布差异，不直接衡量分子功能。
- **功能实测**：表现最好的设计适配体，其荧光强度和结合亲和力约为阳性对照的两倍。这是最佳个例，不代表所有候选的平均增益、成功率或其他 RNA 任务的表现。

**可复用的审查问题**：这个结果测的是目标本身，还是代理指标？报告的是最佳个例，还是有明确分母的总体表现？要外推，先核对候选分母、对照、结果分布与独立复现。2026-11-29 核对范围仅为期刊公开摘要和数据可用性说明，未复核订阅正文或原始数据；上述数字均为作者报告。

## Evidence boundary

### Primary-source points independently checked

以下四项沿用[入库时记录的原始来源](https://github.com/on195594/wiki/blob/main/raw/articles/towardsdatascience-mathematical-experiments-human-machine-teaming-2026-08-15.md)。前两篇论文分别研究五个电荷与三个电荷的情形，不能据此确认个人实验提出的四平衡点候选。

- [arXiv:2607.27197](https://arxiv.org/abs/2607.27197) 的摘要报告五个正点电荷产生至少 24 个非退化临界点，并反驳一般 Maxwell 猜想；论文披露构造想法由模型建议、数学细节由作者验证。
- [arXiv:2607.28785](https://arxiv.org/abs/2607.28785) 的摘要和 Theorem 1.1 把三个正电荷的上界从 12 改进到 6，并披露 Claude 辅助及作者独立验证。
- [Google DeepMind 的 AlphaEvolve 公告](https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/)报告“50 多个问题、约 75% 重现已知最佳、约 20% 改进”，但这是组织自报结果，只能保留为来源特定证据。
- [OpenAI 的单位距离问题公告](https://openai.com/index/model-disproves-discrete-geometry-conjecture/)报告模型提出单位距离反例并由外部数学家检查；这不能外推为一般自治科研能力。

### Not independently established

- 作者的 Hadamard 44 个关闭区域、9 个开放问题和全部代码校准结果未在本次入库中重跑。
- 四平衡点 Maxwell 候选没有专家评审或完整形式化，因此保持 `candidate`。
- “LLM 不能溯因”、AI 会削弱数学家培养管线，以及未来 claim registry 的制度效果都不是本文证明的经验事实。

## Layer routing

- **Wiki**：保留来源、概念、验证层级、负面结果边界与制度问题。
- **Memory**：不写；这不是用户偏好、环境事实或工具 quirk。
- **Skill/reference**：暂不升级；现有验证、研究证据和 evaluator 页面已拥有工程规则，单篇个人案例不足以新增默认门禁。
- **Runtime/config/cron/MCP/wrapper/gateway/provider/profile**：不改变；本文不授权任何自动化扩张。
- **Project validation**：不新建；只有真实科研或 Agent 项目出现“候选产量超过验证能力”的重复问题时，才值得定义项目级 claim ledger 或覆盖向量。

## Relations

- refines: [agent-self-validation-loops](/concepts/agent-self-validation-loops)
- related: [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate), [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [ai-assistance-cognitive-substitution-and-skill-formation](/concepts/ai-assistance-cognitive-substitution-and-skill-formation), [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)

