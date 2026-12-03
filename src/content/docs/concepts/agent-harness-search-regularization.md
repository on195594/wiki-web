---
title: Agent Harness 搜索正则化
created: 2026-09-29
updated: 2026-12-03
type: concept
tags:
  - agent
  - harness
  - optimization
  - evaluation
  - validation
sources:
  - raw/articles/rrsi-harness-search-regularization-2026-09.md
  - https://arxiv.org/abs/2609.24972
  - https://arxiv.org/html/2609.24972v3
  - https://arxiv.org/abs/2507.02825
  - https://www.anthropic.com/engineering/harness-design-long-running-apps
  - https://openai.com/index/harness-engineering/
status: stable
volatility: medium
review_by: 2027-04-10
description: 区分可编辑的 Agent harness 与受约束的候选搜索、评估和采纳过程，结合 RRSI 两侧正则化定量对照、Harness
  半衰期与仓库级渐进披露约束、ABC 防污染留出集及 Goodhart 代理失真约束避免演化基准过拟合。
aliases:
  - rrsi
  - harness-search-regularization
  - Harness演化防过拟合
  - 候选搜索正则化
verified_at: 2026-12-03
---

# Agent Harness 搜索正则化

## Summary

自动演化 Agent harness 时，训练基准上的分数上涨并不等于可迁移的改进。RRSI 的思路是**不预先锁死提示词、工具、控制流或上下文组件，而约束“提出什么改动、如何筛选、何时保留”**。这是一项特定模型和评测条件下的研究机制，不是通用的自动修改授权。

## 两侧约束

- **提案侧**：前期允许少量协同编辑，后期收缩到容易归因的单项编辑；保留候选假设、diff、分数与 token 成本的账本；在收益落入噪声带且搜索停滞时，转向未探索组件。
- **采纳侧**：在昂贵评估前审查任务答案或基准特化逻辑；用未修改 harness 的重复试验估计噪声，而非采信单次微小增益；让额外推理 token 接受收益约束，并审视已失去边际价值的组件。项目主页**演化探索器末尾**明示：噪声带内候选仅因节省 token 或新增结构组件而可获采纳；这是采纳例外，不是前述“停滞时探索未修改组件”的提案策略。
- **迁移检验**：冻结模型、工具和评测设置，将只在一个拆分上演化的最终 harness 原样放到未见任务，连同成功率、推理成本和候选搜索成本一起看；避免把演化集分数当成唯一目标。

## 来源证据与读数边界

[rrsi-harness-search-regularization-2026-09](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/rrsi-harness-search-regularization-2026-09.md) 与论文正文（[RRSI，arXiv:2609.24972v3](https://arxiv.org/html/2609.24972v3)；Table 1/2 与迁移数字在 v1 与 v3 中一致）给出了指定模型（Claude Opus 4.8 等）在 Harvey LAB 与跨领域迁移上的完整对照，核心机制是将演化拆为**提案侧正则化**（随搜索进展从协同编辑收紧到单点可归因编辑、维护假设/diff/成本账本、停滞转向未探索组件）与**采纳侧正则化**（防答案泄漏审查、基线重复试验噪声估计、token 收益约束与低价值组件消融）：

| 演化方法（Harvey LAB，Table 1 / Table 2） | 演化集均分 | 验证集均分 | OOD 均分（JobBench / GDPval / APEX-Agents） | 平均推理 Token | 读数要点 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **H0（初始基线）** | `89.4` | `86.9` | `39.7` | `1.56M` | 零演化基线 |
| **Meta-Harness** | `93.0` | `89.2` | `40.6` | — | 演化集最高但 OOD 泛化受限 |
| **AHE / TTHE / HarnessX** | `90.7` / `91.1` / `91.8` | `88.7` / `88.5` / `89.1` | `39.2` / `38.0` / `39.7` | AHE `~3.82M` | 演化集抬升伴随 OOD 持平或退化 |
| **Unregularized（无正则化）** | `92.8` | `88.9` | `40.3` | `3.80M` | 典型过拟合与推理成本膨胀 |
| **RRSI（双侧正则化）** | `90.5` | `89.2` | **`43.6`**（`40.7` / `52.3` / `37.9`） | **`2.42M`** | 牺牲少量演化集分换取更高 OOD 与更低成本 |

- **跨任务与跨模型迁移实证**：论文报告将仅在 Terminal-Bench 2.1 上演化的最终 harness（40 候选中 5 个采纳、35 个筛掉）原样迁移至未见 SWE-bench Verified，Claude Opus 4.8 从 `82.0` 升至 `83.8`，Gemini 3.5 Flash 从 `76.8` 升至 `79.0`；EngDesign 迁移至 Frontier-Eng 提升 `+4.3` Medal 分（`+24.3%`）；在 Gemini 3.5 Flash 上演化的 harness 迁移至 Gemini 3.1 Flash Lite 从 `11.2` 升至 `14.6`（`+30.4%`）。
- **Token 节省口径核对与读数边界**：论文摘要称跨领域总体节省“约 30%”推理 token，而 Harvey LAB Table 2 具体对比为 `2.42M` vs `3.80M`（降幅约 `36.3%`）；且首个获采纳编辑增加了 token，最终结果才低于未正则化演化，必须分清单项增量、跨领域概括口径与单基准对照，不得将任何单一数值当作通用阈值或跨任务保证。

## Harness 半衰期与仓库级渐进披露约束

2026 年生产工程实践进一步表明，Harness 正则化不仅要防止对评测集过拟合，还必须治理**随模型升级产生的支架腐烂（Harness Half-Life）**与**仓库级上下文膨胀**：

- **模型代际演进下的支架重基线（Harness Half-Life）**：[Anthropic Harness Design（2026-03-24）](https://www.anthropic.com/engineering/harness-design-long-running-apps)指出，围绕旧代模型缺陷构建的补偿性支架会随底座能力跃升迅速退化为“死重（dead weight）”——例如针对 Claude Sonnet 4.5“上下文焦虑”引入的强制上下文重置逻辑，在 Opus 4.5/4.6 上已无必要；为 Opus 4.5 设计的重型 sprint 契约在更强模型上反成冗余约束。`[推论]` 每次主干模型换代时，应借 [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance) 的重基线与退役流程对既有 Harness 组件执行“减法消融”，而不是只增不减。
- **仓库即 Harness 与渐进式披露（Repository-as-Harness）**：[OpenAI Harness Engineering（2026-02-11）](https://openai.com/index/harness-engineering/)在大型工程仓库实践中提出四条可迁移约束：（1）将入口指令文件（如 `AGENTS.md`）控制在约 `100` 行以内，仅充当目录与导航地图，按需渐进式披露深层文档（与 [agent-context-engineering](/concepts/agent-context-engineering) 渐进式披露一致）；（2）用**自带修复建议的自定义 Linter** 将规范直接注入报错反馈，替代冗长静态提示词；（3）为每个独立工作树（worktree）提供可观测日志与验证闭环；（4）通过周期性后台清理任务回收过时规则与废弃脚本，避免“机械约束”演变为维护债务。

## 防基准过拟合与统计门禁联动

`[推论]` 自动或半自动搜索 Harness 候选本质上是对同一评测集执行多轮假设检验，极易触及三类系统性失真，需与邻近治理页形成联合约束：
- **对抗 Goodhart 代理指标失真**：按 [software-engineering-laws-planning](/concepts/software-engineering-laws/software-engineering-laws-planning) 的 Goodhart's Law，一旦固定演化集分数成为直接优化目标，搜索过程会迅速向该集合的偶然特征、提示词措辞或评分器偏好过拟合；因此必须保留冻结的未见任务拆分并同步观察成本与回归指标。
- **防污染与题库生命周期（ABC 准则）**：参考 Yuxuan Zhu 等（2025，[*Establishing Best Practices for Building Rigorous Agentic Benchmarks*](https://arxiv.org/abs/2507.02825)）的报告规范，高价值演化实验应维护**私有留出测试集（R.3）**防止数据泄漏、规划**周期性题目更新与轮换（R.4）**抑制长期过拟合，并始终对照**零改动/平凡基线（R.13）**核验真实净增益（本条依据 2026-11-23 核对的公开论文检查清单提炼）。
- **有效样本量与非劣效晋升门禁**：在同一任务集上反复筛选数十个候选时，不能把同题重跑当成独立证据；应按 [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation) 计算聚类有效样本量 $N_{\text{eff}}$ 并采用同题配对比较，最终晋升前通过 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 的 `Δ_NI` 非劣效与 `C_amort` 摊销成本门禁。

## 适用判断与限制

[推论] 当一个项目已经有可重复的基线、未见任务集、成本计量与回滚边界，却发现连续优化只抬高演化集分数时，可借鉴“候选账本 → 防泄漏 → 噪声与成本对照 → 未见任务检验”的**评估视角**。单篇外部结果不证明在不同模型、harness、预算或生产流量中同样有效；critic 也可能误判，重复评估本身有成本。没有本地对照实验和单独授权，不据此建立自动改写 Skill、prompt、runtime 或全局采纳门禁。

## 与邻近概念的边界

- [fixed-budget-optimizer-selection-aca-case](/concepts/fixed-budget-optimizer-selection-aca-case) 是基于固定 GitHub 提交的跨域源码案例：通过参数校验与调用方预算计算的衔接，说明比较搜索方法时应核对实际评估预算、生效参数和实现版本。它不改变本页的 Agent harness 结论，也不提供跨域性能证据。
- [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops) 管经验与 Skill 如何留证、晋升或回滚，其子页 [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills) 区分任务技能与支持设计元技能；此页只讨论 harness 候选搜索和性能迁移。前者关注经验如何指导环境支持，后者关注候选如何筛选与采纳，不把两项研究组合为已验证方案。
- [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 管应该观察哪些质量与成本维度；此页补充自我改动期间如何筛选候选。
- [agent-self-validation-loops](/concepts/agent-self-validation-loops) 管单次任务的目标—反馈—验证；此页不把一次任务验证等同于跨任务分布外泛化。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- depends_on: [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [agent-self-validation-loops](/concepts/agent-self-validation-loops)
- related: [fixed-budget-optimizer-selection-aca-case](/concepts/fixed-budget-optimizer-selection-aca-case), [agent-knowledge-evolution-and-meta-skills](/concepts/agent-knowledge-evolution-and-meta-skills), [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation), [software-engineering-laws-planning](/concepts/software-engineering-laws/software-engineering-laws-planning), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance)

