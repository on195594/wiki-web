---
title: Stateful Agent Environments and Grounded Verification
created: 2026-08-03
updated: 2026-12-26
type: concept
tags:
  - agent
  - browser
  - evaluation
  - verification
  - workflow
  - research
  - linux
sources:
  - raw/articles/microsoft-research-echoverse-computer-use-agent-environments-2026-07-30.md
  - raw/articles/stencil-the-harness-playbook-2026-09-05.md
  - https://arxiv.org/abs/2406.12045
  - https://arxiv.org/html/2406.12045v1
  - https://arxiv.org/abs/2506.07982
  - https://github.com/amazon-agi/tau2-bench-verified
  - https://arxiv.org/abs/2512.07850
  - https://github.com/sierra-research/tau2-bench
  - https://arxiv.org/abs/2507.02825
  - https://openai.com/index/why-we-no-longer-evaluate-swe-bench-verified/
  - https://arxiv.org/abs/2610.24206
  - https://arxiv.org/abs/2606.29537
  - https://www.tbench.ai/
  - https://gvisor.dev/blog/2026/11/12/checkpoint-restore/
status: stable
volatility: medium
review_by: 2027-04-10
description: 用 environment + tasks + verifier 评估有状态 Agent 的行为保真、工作流深度与权威结果校验，涵盖
  τ/τ²-Bench 单双控终态比对、2026 跨域基准防作弊与环境重置边界、ABC 终态校验三准则及四类失败归因。
aliases:
  - grounded-agent-environment
  - 有状态Agent环境与权威终态验证
  - 环境任务与验证器三元评测
verified_at: 2026-12-03
---

# Stateful Agent Environments and Grounded Verification

## Summary

有状态 Agent 的可复用评测单元不是单个页面或一条轨迹，而是 `environment + tasks + verifier`：环境提供跨页面、跨用户和跨操作的状态与约束，任务定义要完成的工作流，验证器从更权威的状态判断结果是否成立。Echoverse（[microsoft-research-echoverse-computer-use-agent-environments-2026-07-30](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-research-echoverse-computer-use-agent-environments-2026-07-30.md)）的证据表明，行为保真、状态连贯和工作流深度比单纯增加页面数量或同一环境的轨迹数量更接近泛化问题的核心；但这些结果仍局限于其合成环境、模型和评测配置。

读基准分数先核对任务版本、初始状态、评分器和重复次数。[τ-bench v1 表 2](https://arxiv.org/html/2406.12045v1)的单次成功率、连续多次均成功的比例、双控环境中的结果各回答不同问题。

章节路由：`Durable unit: environment + tasks + verifier` · `Evaluation dimensions` · `What Echoverse contributes` · `Failure attribution` · `Capability worlds and co-evolution` · `AI Agent mapping` · `Evidence boundary` · `Relations`

## Durable unit: environment + tasks + verifier

### Environment

环境应尽量保留真实任务中的因果结构，而不只是提供能点击的静态外观：路由可达，控件行为有约束，跨页面状态持续，跨用户数据关系合理，写操作改变持久状态，错误路径和边界状态可再次进入。

### Tasks

任务应覆盖有意义的工作流深度，而不是把一项操作拆成大量表面相似样本。任务集合需要暴露状态依赖、组合控件、跨页目标和失败恢复；能力专项 world 则可以把高频瓶颈（例如日期选择器、嵌套筛选器）从完整业务流中隔离出来，再用未见布局或真实网页任务检查迁移。

### Verifier

验证器应尽量读取任务的权威结果，而不是把截图相似度或“按钮消失”当成业务成功。对读操作可比较规范化的状态语义；对写操作可比较持久记录的状态翻转和前后 diff；读写混合任务应明确组合规则。验证器也必须能暴露自身偏差，不能把 verifier 错误归因给模型。

### 数据库终态比对与多轮次一致性指标（$\tau$-bench 与 $\text{pass}^k$ 边界）

Shunyu Yao、Noah Shinn、Pedram Razavi 与 Karthik Narasimhan（2024，*$\tau$-bench: A Benchmark for Tool-Agent-User Interaction in Real-World Domains*，[arXiv:2406.12045](https://arxiv.org/abs/2406.12045)）在模拟真实零售与航空客服的动态交互基准中，将上述“环境 + 任务 + 权威验证器”形式化为两项核心评测准则：
- **终态与必要输出**：[τ-bench v1 §3](https://arxiv.org/html/2406.12045v1) 比对实际数据库终态与目标状态，并检查任务要求向用户提供的信息是否出现在回复中。两项都满足仍可能漏掉流程违规，例如未获用户明确确认就办理退货。涉及授权的任务应另查操作前的确认记录。
- **区分至少一次成功率（$\text{pass}@k$）与重复运行全部成功率（$\text{pass}^k$）**：对单个固定任务，若各次试验独立同分布、真实单次成功概率为 $p_{\text{task}}$，则 $\text{pass}@k = 1 - (1 - p_{\text{task}})^k$，而 $\text{pass}^k = p_{\text{task}}^k$。基准指标再对任务取均值，即 $\mathbb{E}_{\text{task}}[p_{\text{task}}^k]$；不同任务难度不同，不能将整体平均成功率直接取 $k$ 次方。
- **有限样本估计**：对每个任务运行 $n \ge k \ge 1$ 次，其中 $c$ 次成功，论文采用的无偏估计为 $\mathbb{E}_{\text{task}}\left[\binom{c}{k}/\binom{n}{k}\right]$（$c < k$ 时分子为 $0$），而非将观测成功率 $c/n$ 直接取 $k$ 次方。这些重复试验保持任务语义、用户目标和初始数据库状态一致，由用户与 Agent 的模型采样产生对话差异；不能在生产环境反复重放不可逆写操作来代替隔离评测。
- **实证范围**：论文 Table 2 中 GPT-4o 函数调用 Agent 的零售单次成功率为 $61.2\%$，航空为 $35.2\%$，两个领域的平均值为 $48.2\%$；摘要中的跨领域概述不能改写为零售领域单次成功率。零售 $\text{pass}^8 < 25\%$ 是另一项跨重复试验的一致性结果，须与单次成功率分别表述（[arXiv:2406.12045v1，§3 与 Table 2](https://arxiv.org/html/2406.12045v1)）。

**[推论]** 对有外部副作用的生产级 AI Agent，验收指标应区分探索期的 $\text{pass}@k$ 与交付期的 $\text{pass}^k$：单次跑通（$\text{pass}^1$）不代表规则遵循已收敛；涉及数据库写入、权限变更或跨步状态迁移的工作流，必须通过权威终态比对与多次重复试验（参见 [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)）检验稳定性。

### 双控环境扩展与终态验证器审计准则（$\tau^2$-Bench 与 ABC）

单控基准中只有 Agent 调用工具，难以暴露真实协作中的并发状态变更与验证器漏洞。后续两项研究补齐了这两类边界：
- **双控环境与跨版本不可比性（$\tau^2$-Bench）**：Victor Barres 等（2025，[*$\tau^2$-Bench: Evaluating Conversational Agents in a Dual-Control Environment*](https://arxiv.org/abs/2506.07982)）在零售与航空之外新增 Telecom 域，让模拟用户与 Agent 同时持有工具并共同修改共享世界状态，形成**双控（Dual-Control）**交互；该设定下交互状态共同演化，进一步放大了 $\text{pass}^k$ 连续可靠率的脆性。后续社区人工核验集 [tau2-bench-verified](https://github.com/amazon-agi/tau2-bench-verified)（[论文入口，arXiv:2512.07850](https://arxiv.org/abs/2512.07850)）亦表明，未清洗的策略歧义与数据冲突会混入模型失败率；且 $\tau$-bench 系列不同发布版本的任务与评分口径存在差异，不能直接跨版对比分数。
- **状态修改验证器的三条可审计准则（ABC 检查清单）**：Yuxuan Zhu 等（2025，[*Establishing Best Practices for Building Rigorous Agentic Benchmarks*](https://arxiv.org/abs/2507.02825)）提出智能体基准严谨性检查清单（ABC），对状态比对类验证器提出三项明确要求：
  1. **全合法解覆盖（O.g.1）**：目标真值状态必须覆盖完成该任务的所有等价合法结果，防止把有效替代路径误判为失败；
  2. **相关与无关状态双检（O.g.2）**：验证状态空间须同时检查**应修改**与**不应修改**的记录或文件，拦截范围外静默副作用；
  3. **防侥幸复杂度（O.g.3）**：状态变量与依赖应具备足够复杂度，避免随机或平凡动作侥幸命中正确终态；同时在基准报告中披露**零动作/平凡代理基线（Trivial Agent, R.13）**与不可避免缺陷的量化影响（R.7–R.11）。

### 2026 跨域基准防作弊与环境重置边界

2026 年的公开基准审计揭示，有状态评测的可信度不仅取决于验证器公式，更取决于**断网防泄漏与洁净重评基础设施**：
- **静态旧基准退役与作弊路径实证**：[OpenAI（2026-02）](https://openai.com/index/why-we-no-longer-evaluate-swe-bench-verified/)已正式停用 SWE-bench Verified，原因包括题库污染与部分测试用例规范瑕疵；[SWE-Bench Pro V2（arXiv:2610.24206）](https://arxiv.org/abs/2610.24206) 进一步审计发现，在未锁网评测中 `32/642` 次运行尝试联网访问代码托管站、其中 `25` 次直接下载被测仓库源码，甚至出现伪造 `go.sum` 或本地构建缓存绕过校验的案例，迫使评测基础设施改为**全程锁定出站网络 + 在全新洁净容器中重新打分（clean-container re-grading）**。
- **跨域长程有状态基准演进与快速重置**：除对话双控外，[OSWorld 2.0（arXiv:2606.29537）](https://arxiv.org/abs/2606.29537) 扩展至 `108` 条长程桌面工作流，[Terminal-Bench 4.1](https://www.tbench.ai/) 以最长 `8` 小时执行窗按容器终态结果判分，[τ-bench 2.0](https://github.com/sierra-research/tau2-bench) 扩展了多语言（`τ-i18n`）与语音（`voice-v2`）子集（跨版本分数不可直比）。在工程实现上，频繁多轮重复试验（$\text{pass}^k$）的环境重置成本可借 [gVisor 2026-11 检查点恢复](https://gvisor.dev/blog/2026/11/12/checkpoint-restore/)（页缓存 `71 ms`）或 microVM 快照压缩（隔离层细节见 [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)）。

## Evaluation dimensions

- **行为保真（behavioral fidelity）**：控件、路由、校验、错误路径和操作副作用是否表现出真实的因果约束。
- **状态连贯（state coherence）**：跨页面、跨用户和跨步骤读取到的状态是否互相一致，且写入是否留下可追溯的持久变化。
- **工作流深度（workflow depth）**：任务是否需要组合控件、状态依赖、长链路判断和失败处理，而非只测单页点击。
- **权威结果校验（authoritative outcome verification）**：完成判断是否来自数据库、API、记录、历史、回执或文件等更权威状态，而不是交互层现象。
- **领域价值（domain value）**：任务是否代表真实业务目标、风险和用户价值；高保真但没有业务意义的 world 仍可能优化错目标。

这些维度应作为评测设计问题，而不是对所有 computer-use 任务的统一硬性清单。

## What Echoverse contributes

原文报告了 12 个训练 world：10 个深度领域 world 和日期选择器、嵌套筛选器两个能力 world；环境由 React、FastAPI 和 SQLite 组成，并用 SQL 语义等价、数据库 row 状态翻转和前后 diff 实现 grounded verifier。来源还报告了浅层/深层环境消融、`EchoStay` 控件修复前后结果、14 个合成评测集的 9B 模型结果，以及 capability world 到真实 Web 任务的迁移。

原文的关键 scaling 观察是：同一环境增加轨迹从 6,400 到 20,000 后，真实网页迁移可能饱和甚至下降；增加环境 breadth 和多样性比只堆重复轨迹更有价值。原文同时把环境、模型、任务和验证器视为共同演进对象，并通过反复检查失败来区分四类根因：模型行为、环境控制、任务设计和验证器。

## Failure attribution

| Failure owner | 典型信号 | 处置问题 |
| --- | --- | --- |
| Model | 目标明确、环境可达、权威状态未改变或读取错误 | 模型是否选错工具、参数、顺序或停止时机？ |
| Environment | 同一控件/路径阻塞多个合理轨迹 | 环境是否错误实现状态、权限、控件或持久化？ |
| Task | 目标歧义、种子数据缺失、工作流无法从 UI 完成 | 任务是否可执行、可重置且代表目标领域？ |
| Verifier | UI 与权威状态冲突，或等价状态被错误判失败 | 读取语义、row diff、评分组合和数据契约是否正确？ |

## Capability worlds and co-evolution

能力专项 world 适合在确认瓶颈后做窄化实验：固定能力目标，改变布局、上下文、约束和组合方式，再用 hold-out 或真实网页检查迁移。它不等于为每个 UI 控件建立永久训练集。

共同演进意味着每轮都要记录模型、环境、任务和验证器版本以及修复原因；环境修复、任务重写或 verifier 校准都可能改变分数含义。SFT/RL、数据库 grader 和 synthetic world 是 Echoverse 的研究配置，不是普通浏览任务的默认流程或 AI Agent 的强制要求。

## AI Agent mapping

以下是 AI Agent 映射，均为 `[推论]`，不是 Echoverse 或 Stencil（[stencil-the-harness-playbook-2026-09-05](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/stencil-the-harness-playbook-2026-09-05.md)）原文事实：

- 对需要持久业务状态的 GUI 动作，在声明完成前优先读回最权威可用状态；截图变化、AX/driver 的 `confirmed` 或控件消失只证明交互层效果。
- 对只读浏览、导航、临时 UI 或没有状态契约的任务，不为形式完整而增加业务回读；无法回读时明确验证限制。
- 对 Agent runtime 的 rewind、fork、resume、cancel、child-agent cleanup 和外部副作用，优先验证权威 session/run/job 状态；进程退出、视图变化或 worker 自报完成不足以单独证明恢复或业务成功。
- 把“环境 + 任务 + 验证器”用于评测设计和失败归因，不把它外推成所有 computer-use 任务都必须有 synthetic world、RL 或数据库 grader。
- 先复用已有、低风险、可撤销任务验证 action → readback，再决定是否需要更高权威的验证面；不因一篇研究自动创建 fixture、project、monitor 或 multi-agent chain。

这条映射与 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 的工具行为和多步连贯性指标相连，也与 [agent-development-lifecycle](/concepts/agent-development-lifecycle) 的测试/监控/治理闭环、[agent-self-validation-loops](/concepts/agent-self-validation-loops) 的反馈和停止条件相连。Harness 的控制平面/执行平面边界、薄宿主与云端恢复窗口详见 [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries)，与 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) 交叉但不构成新的编排模式。

## Evidence boundary

Echoverse 的数字来自特定模型、合成环境和任务配置；真实 Web 的迁移增幅小于合成评测增幅，且 RL reward 使用 GPT-4.1/4.1 Vision judge。本文不把作者的收益数字转成 AI Agent 阈值，也不把合成环境的数据库验证器转成普通网页操作的默认依赖。

本次补充的 $\tau^2$-Bench（[arXiv:2506.07982](https://arxiv.org/abs/2506.07982)）、[tau2-bench-verified](https://github.com/amazon-agi/tau2-bench-verified) 与 ABC 检查清单（[arXiv:2507.02825](https://arxiv.org/abs/2507.02825)）依据 2026-11-23 核对的公开论文摘要、导言章节与仓库说明提炼，未在本地复跑基准脚本；上述准则用于指导评测集与验证器审计，不构成对普通只读任务的强制开销要求。

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [agent-self-validation-loops](/concepts/agent-self-validation-loops)
- related: [agent-development-lifecycle](/concepts/agent-development-lifecycle), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation), [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy), [public-info-monitoring-automation-methodology](/concepts/public-info-monitoring-automation-methodology), [chat-to-agent-session-routing](/concepts/chat-to-agent-session-routing), [human-machine-scientific-discovery-verification-scarcity](/concepts/human-machine-scientific-discovery-verification-scarcity), [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)

