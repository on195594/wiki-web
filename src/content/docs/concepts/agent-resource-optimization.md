---
title: Agent Resource Optimization
created: 2026-05-21
updated: 2026-12-26
type: concept
tags:
  - agent
  - llm
  - optimization
  - workflow
  - research
  - model-profiles
sources:
  - raw/articles/minimax-bunny-attention-efficiency-2026-12-26.md
  - https://x.com/Shijie_MiniMax/status/2135958034560291222
  - https://arxiv.org/abs/2612.13801
  - raw/articles/towardsdatascience-agent-planning-operations-research-2026-05-20.md
  - raw/articles/langchain-model-router-in-harness-2026-10-01.md
  - https://arxiv.org/abs/2305.05176
  - https://arxiv.org/html/2406.18665v4
  - https://arxiv.org/html/2601.06007v2
  - docs:https://platform.claude.com/docs/en/build-with-claude/prompt-caching#pricing
  - https://arxiv.org/abs/2610.28577
  - https://arxiv.org/abs/2610.34817
  - https://manus.im/blog/Context-Engineering-for-AI-Agents-Lessons-from-Building-Manus
  - docs:https://code.claude.com/docs/en/prompt-caching
  - https://arxiv.org/abs/2408.03314
  - https://arxiv.org/abs/2412.21187
  - https://arxiv.org/abs/2603.07915
  - https://arxiv.org/abs/2604.05164
status: stable
description: 定义预算与能力约束下的 Agent 资源优化：结合整数规划（ILP）、跨模型路由、前缀 KV-Cache 经济学、按步推理深度路由与六参数裁决矩阵。
volatility: medium
review_by: 2027-01-31
verified_at: 2026-11-02
aliases:
  - agent-resource-routing
  - model-routing-optimization
  - Agent资源优化与模型路由
  - 推理预算与缓存经济学
---

# Agent Resource Optimization

## Summary

多 Agent 与自动化系统的资源规划本质是带约束优化：在预算、能力覆盖、延迟、容量与风险边界内决定保留哪些组件、任务分派给谁以及请求与推理算力如何路由（补充 [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) 拓扑取舍与 [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) 成本延迟观测）。核心目标是在**质量非劣效约束下降低全链路任务完成成本**，而非单纯压低单次调用 Token 单价。

## 1. 四类运筹规划视角与整数线性规划 / 路由形式化

基于 [towardsdatascience-agent-planning-operations-research-2026-05-20](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/towardsdatascience-agent-planning-operations-research-2026-05-20.md)（原文 Python + `gurobipy`/Gurobi 合成算例中的 `$20k`、`$4,000`、`215M Token`、`40.6%`、`33%` 仅作数量级示意，不充当默认阈值或技术栈绑定），先将系统问题映射为四类决策模型：
- **集合覆盖（Set Covering）**：用最少 Agent/Skill 覆盖必需能力，识别重叠合并点；
- **指派问题（Assignment）**：按研究、审查、验证专长匹配 Worker，父 Agent 保综合与终验权；
- **背包选择（Knapsack）**：在含 API 账单、上下文窗口、人类注意力与失败恢复的总预算内评估哪些自动化或子代理编排值得采用与保留；
- **网络流路由（Network Flow）**：在节点容量与通信成本约束下做轻重任务与混合模型分流（须经项目验证，不直改默认运行时）。

结合 [FrugalGPT（2023 / TMLR 2024, arXiv:2305.05176）](https://arxiv.org/abs/2305.05176) 与 [RouteLLM（ICLR 2025, arXiv:2406.18665v4）](https://arxiv.org/html/2406.18665v4) 的形式化表达：

1. **能力覆盖与预算背包 ILP**：设候选集 $j \in \{1, \dots, M\}$（启用成本 $c_j$、资源占用 $w_j$、能力覆盖 $a_{ij} \in \{0, 1\}$、启用变量 $x_j \in \{0, 1\}$）：
   $$\min_{\mathbf{x} \in \{0,1\}^M} \sum_{j=1}^{M} c_j x_j \quad \text{s.t.} \quad \sum_{j=1}^{M} a_{ij} x_j \ge 1 \;\; (\forall i \in \{1, \dots, K\}), \quad \sum_{j=1}^{M} w_j x_j \le B_{\text{budget}}$$
   `[推论]` 能力列向量 $\mathbf{a}_{\cdot, j_1} \approx \mathbf{a}_{\cdot, j_2}$ 高度共线的冗余工具/子代理不扩大覆盖度，反而挤占预算并加剧工具选择扇出干扰（见 [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture)）。

2. **阈值路由（RouteLLM）、级联停止（FrugalGPT）与全链路期望成本**：RouteLLM 学习强模型胜率 $\hat{P}_\theta(\text{win}_{\text{strong}} \mid q) \ge \alpha$ 作单步二元分派；FrugalGPT 按成本递增链 $M_1, \dots, M_L$ 依可靠性函数 $g_l(q, y_l) \ge \theta_l$ 早停或升级。`[推论]` 计入路由器开销 $C_{\text{router}}$、升级概率 $p_{\text{escalate}}(q)$、中途换模缓存折损 $\Delta C_{\text{cache}}$ 与返工成本 $C_{\text{rework}}$ 后，全链路期望成本须满足：
   $$\mathbb{E}[C_{\text{route}}(q)] = C_{\text{router}} + \mathbb{I}(R_\alpha(q) = M_{\text{weak}})\Big(C_{\text{weak}}(q) + p_{\text{escalate}}(q)\big(C_{\text{strong}}(q) + \Delta C_{\text{cache}} + C_{\text{rework}}\big)\Big) + \mathbb{I}(R_\alpha(q) = M_{\text{strong}})C_{\text{strong}}(q) < \mathbb{E}[C_{\text{strong}}(q)]$$
   且任务质量通过非劣效边界 $\delta_{\text{NI}}$ 检验（见 [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)）。

### 给每件合格交付同时记两笔成本

[推论] 参考[MiniMax Bunny 案例](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/minimax-bunny-attention-efficiency-2026-12-26.md)，在任务难度、验收标准和时限可比时，把执行、协调、后台压缩与返工的机器成本，以及用户切换、重读、催问与返工的时间，分别除以合格交付数。失败尝试的开销也计入分子，另报完成率；没有合格交付时只报失败与总投入。

若省下模型调用却让人逐条复核日志，成本只是发生了转移。没有明确时间估值时分列两项，不把 Token 和分钟相加。目标取舍及必要审批单列，不能把取消审批算成效率提升。通知分级见 [ai-agent-human-outcome-design-principle](/concepts/ai-agent-human-outcome-design-principle)。

## 任务上下文驱动的模型分层：Open SWE 案例

LangChain 在 [langchain-model-router-in-harness-2026-10-01](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/langchain-model-router-in-harness-2026-10-01.md)（2026-10-01 工程博客自报结果）在首条用户消息按任务上下文选模并沿用整轮会话（`[推论]` 核心在于由握有任务、提示词与工具上下文的层决策，物理上在 Harness 或网关并非本质）：
- **线上 A/B 证据与反例**：`973` 个会话 50/50 A/B 对照全量最强模型，路由组会话 LLM 成本中位数降 **`64%`**（均值降 `42%`、P90 降 `37%`），已合并 PR 率 `29.2%` vs 对照组 `27.3%`（`p = 0.49`，未显差异不证明质量等价或免除返工审查负担）；另一轮对照全量快速模型的 50/50 试验因拖累工程师效率在一天内提前终止，警示须避免无差别低价替代或把多 Agent 数量误当成质量。
- **采用边界**：先核简单静态分流是否够用再考虑分类器；首轮静态选模不响应中途意图变更，跨模切换易损前缀缓存（案例内 TTL、三档模型与流量占比不作通用默认推荐）。

## 前缀缓存经济学与静默失效边界

长程 Agent 输入输出极度不对称：[Manus（2025-07-18）](https://manus.im/blog/Context-Engineering-for-AI-Agents-Lessons-from-Building-Manus)报告生产平均输入输出 Token 比约 **`100:1`**（单任务约 `50` 轮调用）；[arXiv:2610.28577](https://arxiv.org/abs/2610.28577) 测得长轨迹 KV-Cache 读取占 API 总成本达 **`82.4%`**；[arXiv:2601.06007v2](https://arxiv.org/html/2601.06007v2) 在 DeepResearch Bench `500` 会话（`10,000-token` system prompt）实测策略性边界缓存降本 **`41%–80%`**、改善 TTFT **`13%–31%`**，且优于为动态工具输出盲目付写溢价的全量缓存。

1. **`[推论]` 写/读回本方程与失配代价**：设稳定前缀 $L_{\text{pre}}$、输入单价 $p_{\text{in}}$、写倍率 $\alpha_w \ge 1$、读折扣 $\alpha_r < 1$、重建前命中次数 $H$（[Claude API](https://platform.claude.com/docs/en/build-with-claude/prompt-caching#pricing) 自动与显式断点同写价；客户端分层与 TTL 见 [hermes-model-specific-harness-profiles](/concepts/hermes-model-specific-harness-profiles)），净节省为：
   $$\Delta C_{\text{save}}(H) = L_{\text{pre}} \cdot p_{\text{in}} \cdot \big(H(1 - \alpha_r) - (\alpha_w - 1)\big) > 0 \iff H > \frac{\alpha_w - 1}{1 - \alpha_r}$$
   单轮失配 $L_{\text{miss}}$ 个本可命中 Token 的额外代价约为 $L_{\text{miss}} p_{\text{in}}(\alpha_w - \alpha_r)$（重写）或 $L_{\text{miss}} p_{\text{in}}(1 - \alpha_r)$（转未缓存读）；长短 TTL 选型须按落在两档之间的实际回访频次权衡写溢价。

2. **三大前缀破坏反模式与防护**：
   - **头部动态值与无序 JSON**：秒级时间戳或键序漂移逐轮击穿前缀；须坚持仅追加（append-only），动态元信息置尾（[Manus 2025](https://manus.im/blog/Context-Engineering-for-AI-Agents-Lessons-from-Building-Manus)、[arXiv:2601.06007v2](https://arxiv.org/html/2601.06007v2)）。
   - **中途增删工具定义**：因 `tools → system → messages` 顺序，原地移除工具清零后续缓存；优先用延迟工具搜索或状态机掩码（[Claude Code Caching Docs](https://code.claude.com/docs/en/prompt-caching)）。
   - **原地摘要重算与静默误配**：黑盒 API 下原地裁剪旧消息触发重算（[arXiv:2610.28577](https://arxiv.org/abs/2610.28577) 的 `drop/repos` 滚动丢弃虽提分 `1.7`、降本 `27.7%`，但依赖自托管引擎支持）；[Silent and Costly（ICSE 2027，arXiv:2610.34817）](https://arxiv.org/abs/2610.34817)归因 `10` 个开源系统 `120` 个缓存 PR，并用 `CACHELINT` 在 `571` 个项目检出 `32` 处无报错静默误配（精确率 `0.86`，`21` 处确认、`18` 处修复），须将命中率纳入可观测门禁。

## 单模型按步推理深度路由（Test-Time Compute 与防过度思考）

- **自适应分配 vs. 过度思考**：Snell 等（ICLR 2025，[arXiv:2408.03314](https://arxiv.org/abs/2408.03314)）证明按难度分配测试期算力较 Best-of-N 提效逾 `4×` 并助小模型等算力越级 `14×` 大模型；Chen 等（[arXiv:2412.21187](https://arxiv.org/abs/2412.21187)）指出推理模型在简单步**过度思考（Overthinking）**既烧钱增延迟又可能推翻正确中间结论。
- **步级努力度路由实证**：**ARES**（[arXiv:2603.07915](https://arxiv.org/abs/2603.07915)）按交互历史预测步级 `high/medium/low` 档位，在 TAU-Bench / BrowseComp-Plus / WebArena 上同模保 KV-Cache 最高省 **`52.7%` 推理 Token**（非含前缀总账单）；**TAB**（[arXiv:2604.05164](https://arxiv.org/abs/2604.05164)）用全局约束 MDP + GRPO 在数学推理省最高 `35%` Token / `30%` 延迟（预知子问题版 `40%`），迁移工具/对话/终端任务上限为 `20%` Token / `15%` 延迟。
- **落地顺序**：`[推论]` 引入微调/RL 路由器前，先落前缀缓存卫生与阶段静态分档（规划排障高档、机械拉取低档），并实测目标网关切 effort 是否保留缓存（2024–2026 新增预印本按公开摘要与导言核对，未通读附录且不构成自动改 runtime/skills/cron 授权；项目验证宜先对现有 skills/scripts/subagent 做只读覆盖与冗余盘点，沉淀边界见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)、[hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)）。

## [推论] 参数化资源优化与工具选择裁决矩阵（`C_cov / R_route / P_tool / M_margin / K_cache / E_effort`）

结合本页、[ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture) 与 [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop)，多模型资源路由与工具裁剪、缓存配置按六参数核验（无跨项目默认常数）：

| 参数符号 | 优化维度与形式化判据 | 架构准入与门禁条件 | 违背退化与处置 |
| :--- | :--- | :--- | :--- |
| $C_{\text{cov}}$ | **最小能力覆盖**：$\min \sum_j c_j x_j \text{ s.t. } \mathbf{A}\mathbf{x} \ge \mathbf{1},\; \mathbf{w}^\top\mathbf{x} \le B_{\text{budget}}$ | 新增 Agent/Skill/Tool 须填补未覆盖能力行；重叠列向量优先合并入既有 owner | 工具膨胀稀释注意力、推高误选率；盘点合并冗余项 |
| $R_{\text{route}}$ | **全链路路由净节省**：$\mathbb{E}[C_{\text{strong}}] - \mathbb{E}[C_{\text{route}}(q)] > 0$ 且过 $\delta_{\text{NI}}$ 非劣效门禁 | 计入 $C_{\text{router}}$、升级重跑 $p_{\text{escalate}}$、缓存折损 $\Delta C_{\text{cache}}$ 与返工 $C_{\text{rework}}$；优先会话/子任务边界分流 | 廉价模型多轮重试或击穿缓存造成假节省；退回单模型或静态分流 |
| $P_{\text{tool}}$ | **工具四阶漏斗与 Top-K 增益**：$P_{\text{succ}} = P_{\text{avail}} P(t^* \in \mathcal{C}_K) P(\text{sel} \mid \mathcal{C}_K) P(\text{exec} \mid \text{sel})$ | 动态检索须满足 $R_K \cdot S_K > S_N$ 且 Schema 节省覆盖检索延迟与维护开销 | 小工具集过早加向量检索致漏召回；优先用静态任务型 toolset |
| $M_{\text{margin}}$ | **候选区分间隔与 CEGIS 门禁**：$\Delta s_{1,2}(q) \ge \tau_{\text{margin}}$；$\exists P \in \mathcal{L}(G),\; \forall x \in E_k,\; \Phi(P, x)$ | 相近写工具竞争（$\Delta s_{1,2} < \tau_{\text{margin}}$）或缺必填参时强制澄清；合成循环须经留出集验证 | 相似写工具静默误调或训练集过拟合；阻断强猜并做 Holdout 复核 |
| $K_{\text{cache}}$ | **前缀缓存回本与命中率**：$H > \frac{\alpha_w - 1}{1 - \alpha_r}$，同测总命中率 $r_{\text{hit}} = \frac{T_{\text{read}}}{T_{\text{uncached}} + T_{\text{create}} + T_{\text{read}}}$ 与读写比 $T_{\text{read}}/T_{\text{create}}$ | 稳定指令与工具置顶冻结、动态置尾、掩码替代删工具；监控网关剥离标记并按回访间隔选 TTL | 动态头部或网关剥离致每轮全价重算，或短爆发误用高溢价长 TTL；排查前缀 diff |
| $E_{\text{effort}}$ | **步级推理努力度**：按步分配 $e_t \in \mathcal{E}$，质量非劣效且总推理成本下降 | 同模区分简单拉取步与复杂规划步抑制过度思考；切档前核验网关是否保前缀缓存 | 简单步空耗思维链或切档触发重复 prefill；改用阶段静态分档 |

## Relations

- refines: [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework)
- related: [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities), [hermes-model-specific-harness-profiles](/concepts/hermes-model-specific-harness-profiles)

