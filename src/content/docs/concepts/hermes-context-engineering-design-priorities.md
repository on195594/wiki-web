---
title: AI Agent Context Engineering Design Priorities
created: 2026-04-16
updated: 2026-11-30
type: concept
tags:
  - agent
  - llm
  - context-engineering
  - workflow
  - decision
sources:
  - raw/articles/tds-rag-isnt-enough-context-engineering-2026-04-14.md
  - raw/articles/github-copilot-cost-efficient-coding-2026-09-02.md
  - https://arxiv.org/abs/2307.03172
  - https://arxiv.org/abs/physics/0004057
  - https://arxiv.org/abs/2610.28577
  - https://manus.im/blog/Context-Engineering-for-AI-Agents-Lessons-from-Building-Manus
  - https://arxiv.org/html/2502.05167v3
  - https://arxiv.org/html/2611.04169v1
  - https://arxiv.org/html/2611.34147v1
  - https://aclanthology.org/2026.emnlp-main.2396/
status: stable
description: 定义 AI Agent
  上下文工程的预算控制、片段排序、保真压缩与历史衰减优先级，并维护分层有效窗口预算、边际价值密度、端到端总成本与关键事实保留率探针评估模型。
aliases:
  - agent-context-engineering-design-priorities
  - 上下文工程设计优先级
  - 预算排序压缩与历史衰减
volatility: medium
review_by: 2027-03-02
verified_at: 2026-11-02
---

# AI Agent Context Engineering Design Priorities

## Summary
基于 [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)（及 [tds-rag-isnt-enough-context-engineering-2026-04-14](https://github.com/on195594/wiki/blob/4bc44ec504bb13cd24d3d168b3ce1f757c820a53/raw/articles/tds-rag-isnt-enough-context-engineering-2026-04-14.md)）的结论，AI Agent 若要提升长对话、复杂任务与多步工作流的稳定性，重点不该只放在“再接更多检索源”，而应优先建设一层可度量的 context engineering：明确决定哪些信息进入上下文、如何按边际效用排序、在不破坏前缀缓存与关键约束的前提下如何压缩，以及何时将长期知识写回外部载体。执行面总纲见 [agent-context-engineering](/concepts/agent-context-engineering)，单屏装配清单见 [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)。

## Diagnose before adding controls

先在目标任务中确认是否存在上下文超限、重复回读、旧状态污染或关键约束丢失，再检查宿主已有的压缩、检索和预算能力。下面列出候选改进方向，不声称任何 Agent 当前缺少这些组件，也不要求新增统一调度器。

GitHub Copilot 的公开工程案例 [github-copilot-cost-efficient-coding-2026-09-02](https://github.com/on195594/wiki/blob/4bc44ec504bb13cd24d3d168b3ce1f757c820a53/raw/articles/github-copilot-cost-efficient-coding-2026-09-02.md) 提供了一个关键校准：上下文优化的目标应是任务端到端总成本和结果质量，而不是单次 tool result 的 Token 数。压缩后若触发回读、重跑或额外交互，便是失败信号；源码和任意脚本结果应优先保真，搜索结果应无损重排，只有重复性噪声适合选择性压缩。

## Improvement priorities when a gap is observed
优先级建议按收益 / 实施难度排序，而不是按概念完整度排序。

### Priority 1: token budget control
先做预算治理：为 system prompt、conversation history、wiki / retrieval、memory / skills 设定明确预算上限，避免单一来源挤爆有效注意窗口；超限时按固定策略转储或裁剪，严禁隐式截断系统硬边界。

落地形态：在 prompt assembly 前增加 budget planner，输出每类上下文的配额、实际占用及超限裁剪原因。

### Priority 2: context source ranking
第二步做跨来源片段级优先级排序：不只决定“查哪些源”（路径顺序见 [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path)），还统一比较具体候选片段的相关性、长期性、可信度、去重后新颖度与 Token 成本。

落地形态：按边际价值密度输出去重后的 top-N context blocks，淘汰同键旧版本以消除语义竞争。

### Priority 3: context compression
第三步做面向结构保真与缓存友好的压缩，而不是一开始就做复杂记忆系统（动静态子面算子见 [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples) 与 [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing)）。

- **`[推论]` 前缀不可变前置约束**：在托管 API 场景下应将稳定指令与工具定义冻结在前缀顶部、动态检索与工具观察追加在尾部，避免每轮重排或原地改写旧消息击穿 KV-Cache（[Cache Engineering for Agents，arXiv:2610.28577](https://arxiv.org/abs/2610.28577) 指出原地改写引发重算的本质，其 `drop`/`repos` 属自托管引擎原语；托管侧对策见 [Manus 2025](https://manus.im/blog/Context-Engineering-for-AI-Agents-Lessons-from-Building-Manus) 及 [agent-resource-optimization](/concepts/agent-resource-optimization)）。
- **按源差异化压缩**：wiki 保留 summary 与适用边界；session 保留已确认意图、决策与未决事项；external docs 保留 claim、证据指针与适用条件。

### Priority 4: memory decay and carry-forward rules
第四步才是显式做历史衰减与跨层结转：会话历史按 active（全量近期交互）/ warm（结构化状态或高水位断点摘要）/ cold（外部归档，默认不入窗）三层流转，通过 write-back 把持久知识经 [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow) 沉淀为长期资产。

## Design rule & implementation order

4 条核心设计规则：（1）先预算，后拼装；（2）先排序去重，后按需压缩；（3）先把持久知识写回外部载体，再减轻窗口负担；（4）在调试模式下让入选理由、淘汰原因与预算瓶颈可审计。

推荐渐进落地顺序：`budget planner` → `candidate block scoring / deduplication` → `cache-aware source-specific compression` → `active/warm/cold history model` → `context assembly observability & retention probes`。

## 参数化上下文预算与总成本评估模型（`B_ctx / U_blk / C_total / R_probe`）

**[推论]** 本节作为上下文集群四参数评估模型的唯一主维护位置（SSOT），结合位置退化（[Liu et al., TACL 2024](https://arxiv.org/abs/2307.03172)）、信息瓶颈（[Tishby et al., 1999](https://arxiv.org/abs/physics/0004057)）与总成本校准（[github-copilot-cost-efficient-coding-2026-09-02](https://github.com/on195594/wiki/blob/4bc44ec504bb13cd24d3d168b3ce1f757c820a53/raw/articles/github-copilot-cost-efficient-coding-2026-09-02.md)），定义四个可选治理变量（具体配额由目标项目实测标定，不预设硬编码默认值）：

| 参数 | 定义与形式化关系 | 越界信号与治理动作 |
| :--- | :--- | :--- |
| **`B_ctx`** | **分层有效窗口预算**：$B_{\text{ctx}} = B_{\text{sys}} + B_{\text{state}} + B_{\text{ret}} + B_{\text{obs}} + B_{\text{res}} \le W_{\text{eff}}$（划拨静态基荷、状态、检索、观察与生成余量） | $B_{\text{obs}}$ 挤占状态或余量时先转储/掩码，禁截断硬边界；自主折叠时，为下一次观察和生成留足余量，并按任务实测触发水位 |
| **`U_blk`** | **边际价值密度**：$u_i(S) = \frac{\text{Rel}_i \cdot \text{Trust}_i \cdot \nu_i(S)}{c_i}$，硬约束置首、待消费观察置尾（[arXiv:2307.03172](https://arxiv.org/abs/2307.03172)） | 高重复切片（$\nu_i(S) \to 0$）降级为 AST 签名或指针；同键状态更新后立即驱逐旧版本 |
| **`C_total`** | **端到端总成本**：$\sum_{t} (C_{\text{uncached}} + C_{\text{cache\_w}} + C_{\text{cache\_r}} + C_{\text{output}} + C_{\text{tool}}) + P_{\text{reread}} \Delta C_{\text{recovery}}$（[arXiv:2610.28577](https://arxiv.org/abs/2610.28577)） | 前缀频繁失效推高未缓存开销，或有损摘要拉长总轮数与回读率时，改用仅追加裁剪或批量断点压缩 |
| **`R_probe`** | **关键事实保留率探针**：$R_{\text{probe}} = \lvert \mathcal{F}_{\text{retained}}(T) \rvert / \lvert \mathcal{F}_{\text{mandatory}} \rvert$，检验必保约束集完整度 | $R_{\text{probe}} < 1$（目标、禁令、路径、Schema/工具配置或未决报错丢失）时阻断写操作并由宿主重挂载 |

实证标定边界：
- **竞争折算有效窗口与水位锚定**：在 NoLiMa 的非字面匹配任务上，多款标称长窗口模型远未用满窗口就跌破短上下文基线的 85%；这一有效长度不能直接作为其他任务的配额（[NoLiMa, ICML 2025](https://arxiv.org/html/2502.05167v3)），同键冲突陈述会触发注意力稀释 $\log(1/a^*)$（[Liu, 2026-11](https://arxiv.org/html/2611.04169v1)）；NOOA 的自主折叠消融中，移除水位提示后部分模型过早压缩且得分下降；不能据此规定服务端压缩或其他模型的触发比例（[NOOA, 2026-11](https://arxiv.org/html/2611.34147v1)）。
- **探针能检出什么**：`R_probe` 只检查预先列出的必保项。要区分 [Wang et al.（EMNLP 2026 综述）](https://aclanthology.org/2026.emnlp-main.2396/)归纳的三阶段故障，还要记录触发时机和回读结果：压缩前误触发或误删硬约束（`F1`）、压缩中静默丢弃限制条件或不确定性（`F2`）、压缩后虽存外部原文却从不回读（`F3`）。

## What not to do & why this matters
不建议一上来就训练重型 memory model、把污染历史全量向量化指望自动纠偏、无预算上限地塞满标称窗口，或只看单轮压缩率而忽略缓存击穿与轨迹拉长。context engineering 不是锦上添花，而是连接检索、状态机与验证门禁的核心控制面。

## Relations

- depends_on: [llm-context-engineering-layer](/concepts/llm-context-engineering-layer)
- related: [agent-context-engineering](/concepts/agent-context-engineering), [agent-context-prompt-tools-and-examples](/concepts/agent-context-prompt-tools-and-examples), [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [agent-resource-optimization](/concepts/agent-resource-optimization)

