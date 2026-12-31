---
title: Agent 工具与跨边界互操作范式对照
created: 2026-11-25
updated: 2026-12-26
type: comparison
tags:
  - agent
  - mcp
  - tool
  - skills
  - comparison
  - orchestration
  - architecture
  - decision
sources:
  - https://modelcontextprotocol.io/specification/2026-07-28
  - docs:https://agentskills.io/specification
  - https://www.linuxfoundation.org/press/agentic-ai-foundation-announces-four-new-projects-agent-skills-open-responses-openenv-and-opensandbox
  - https://lfaidata.foundation/communityblog/2025/08/29/acp-joins-forces-with-a2a-under-the-linux-foundations-lf-ai-data/
  - https://a2a-protocol.org/latest/whats-new-v1/
  - https://a2a-protocol.org/latest/topics/a2a-and-mcp/
  - https://a2a-protocol.org/latest/topics/key-concepts/
  - https://a2a-protocol.org/latest/topics/streaming-and-async/
  - https://github.com/a2aproject/A2A/releases
  - https://agent2agent.info/docs/reference/interoperability/
  - https://agent2agent.info/docs/guides/task-runtime/
  - https://arxiv.org/html/2609.10871v1
  - https://arxiv.org/html/2610.23449v1
  - https://arxiv.org/html/2610.23707v1
  - https://arxiv.org/html/2610.41905v1
  - https://arxiv.org/html/2602.14878v1
  - https://arxiv.org/html/2602.12670v4
  - https://arxiv.org/pdf/2610.30157
  - https://www.scalekit.com/blog/mcp-vs-cli-use
  - https://stacklok.com/blog/mcp-vs-cli-tools-why-security-changes-the-answer/
  - https://blog.cloudflare.com/code-mode-mcp/
  - https://www.anthropic.com/research/advanced-tool-use
  - https://arxiv.org/html/2602.00933v1
  - https://arxiv.org/html/2512.24565v5
  - concepts/mcp-stateless-architecture-and-authorization-boundaries.md
  - concepts/ai-agent-tool-selection-architecture.md
  - concepts/agent-skill-governance-and-reversible-state.md
  - concepts/subagent-orchestration-patterns.md
status: stable
volatility: medium
verified_at: 2026-11-25
review_by: 2027-03-25
description: 比较 CLI、Skills、MCP、Code Mode/PTC 与 A2A，区分工具发现成本、实付账单、任务成功率和权限边界。
aliases:
  - cli-skills-mcp-a2a-comparison
  - agent-interoperability-paradigms
  - 工具互操作范式对照
  - Agent工具与协议选型
---

# Agent 工具与跨边界互操作范式对照

## Summary

先判断要调用工具、复用流程还是委托另一个代理，再按授权边界筛选可行方案，最后在相同任务上比较成功率、延迟和实付成本。协议版本和厂商案例见下文，组织归属可查 [AAIF 公告](https://www.linuxfoundation.org/press/agentic-ai-foundation-announces-four-new-projects-agent-skills-open-responses-openenv-and-opensandbox)与 [ACP 和 A2A 合并公告](https://lfaidata.foundation/communityblog/2025/08/29/acp-joins-forces-with-a2a-under-the-linux-foundations-lf-ai-data/)。

以下三项取舍分别有不同的证据范围。
- **工具发现与账单**。对同一批任务分别记录输入量、缓存读写、工具调用、实付金额和完成率。按需加载能减少输入，并不保证等比例省钱；先过滤大结果和减少工具定义是两种不同优化（§2.1）。
- **流程复用**。[SkillsBench](https://arxiv.org/html/2602.12670v4) 的精编 Skill 在样本中平均提分，但也有任务退步。`1–3` 个模块是分组观察，不能据此确定本项目的最优数量。
- **委托与权限**。先核对凭据隔离、审计与委托范围。人数无法证明环境安全，也无法单独预测总拥有成本。跨组织采用 A2A 时，按目标版本核对互操作约定和实际授权检查，见 §2.4。

章节路由：`1. 六类能力与跨边界互操作范式全维对照` · `2. 关键实证边界与反直觉权衡（2025–2026 基准对账）` · `3. [推论] 六参数范式选型裁决矩阵` · `4. 证据边界与不推广事项` · `Relations`

## 1. 六类能力与跨边界互操作范式全维对照

| 能力范式 | 抽象方向与暴露原语 | 静态与缓存后成本特征 | 实证可靠性与退化边界 | 凭据隔离、合规与适用域 |
| :--- | :--- | :--- | :--- | :--- |
| **CLI / Bash 原生调用** | 纵向本地进程调用；复用命令行 `--help`、管道与退出码 | 静态开销约 `0–600` tok；单用户理想路径最低（GitHub 读任务 `1.4k–9.4k` tok，[Scalekit](https://www.scalekit.com/blog/mcp-vs-cli-use)），但自治长跑因非结构化文本重试可隐性膨胀 `3–8×`（[arXiv:2610.30157](https://arxiv.org/pdf/2610.30157)） | Scalekit 读任务 `25/25` 通过；跨操作系统或 CLI 版本升级时文本解析脆弱，易发生静默截断 | 检查子进程可用的凭据和登录态。按任务隔离权限，即使单人使用也要核对（[Stacklok](https://stacklok.com/blog/mcp-vs-cli-tools-why-security-changes-the-answer/)） |
| **CLI / 工具 + 精编 Agent Skills** | 程序性方法层（[Agent Skills 规范](https://agentskills.io/specification)）；三层渐进披露 `SKILL.md` + 脚本/参考 | 目录索引约 `100` tok/项，按需激活约 `1.2k` tok；800-token `gh` Skill 可减少约 `1/3` CLI 试探调用与延迟（[Scalekit](https://www.scalekit.com/blog/mcp-vs-cli-use)） | `1–3` 个紧凑模块提分 `+19.0~21.5` pp；同时挂载 `≥4` 个稀释至 `+10.1` pp；长篇百科文档仅 `+0.7` pp；**运行时自生成 Skill 反降 `-8.1~-11.5` pp**（[SkillsBench](https://arxiv.org/html/2602.12670v4)） | 不独立持有权限，完全继承底层工具边界；外部社区技能包存在指令投毒风险，须走版本锁定与审查门禁（见 [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary)） |
| **扁平直连 MCP（全量预载）** | 纵向标准化 JSON Schema 工具/资源调用（[MCP 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28)） | 全量定义占用上下文；缓存可降低账单，但不缩短请求。规模对照见 §2.2 | [MCP-Atlas](https://arxiv.org/html/2602.00933v1) 最高通过率 `62.3%`（`36.0%` 失败源于漏调工具）；部分模型在 [MCPAgentBench](https://arxiv.org/html/2512.24565v5) 双并行调用题有效分跌至 `0` | **多租户企业基线**：服务端隔离凭据、OAuth 2.1 + PKCE + RFC 8707 受众绑定与结构化审计，需按实际部署验证 |
| **分层检索网关** | 先发现服务，再按需加载工具定义 | 节省的输入要抵扣检索成本（§2.1） | 分开测试找全工具、任务完成和间接注入风险（§2.2） | 多源集成需覆盖前置依赖；不能只按候选工具数量选型 |
| **Code Mode / PTC 沙箱编排** | 用代码在受控环境调用工具，先过滤再返回 | 分开算接口定义、代码生成与返回值（§2.1） | 分页、连接和聚合可用确定性测试；仍需核验生成的代码 | 复核执行隔离、凭据、出网、数据保留与写权限；能执行不等于获授权 |
| **A2A v1.0.1 跨代理任务委托** | 横向“客户端 Agent ↔ 远端不透明 Agent”长程协作（[A2A v1.0](https://a2a-protocol.org/latest/whats-new-v1/) / [A2A and MCP](https://a2a-protocol.org/latest/topics/a2a-and-mcp/)） | 主上下文仅感知 `/.well-known/agent-card.json` 摘要与最终 `Artifact`，彻底免除暴露远端内部百级工具 Schema 与推理轨迹；网络与状态机往返开销最高 | 原生 9 态 `TASK_STATE_*`、SSE 流与带 JWT+JWKS 防伪的异步推送（[Streaming & Async](https://a2a-protocol.org/latest/topics/streaming-and-async/)）；缺版本头时核实是否回退至 `v0.3`（[A2A Interop](https://agent2agent.info/docs/reference/interoperability/)，见 §2.4） | 跨组织、跨云或异构框架不透明边界；须在网关强制拦截未绑定 `contextId` 注入、执行 RFC 8693 OBO 换票并将返回 `Artifact` 视为不可信输入（[A2ABreak](https://arxiv.org/html/2609.10871v1)） |

## 2. 关键实证边界与反直觉权衡（2025–2026 基准对账）

### 2.1 输入量、缓存与实付账单

[Arcade 论文表 3](https://arxiv.org/html/2610.23707v1)用同一批任务比较按需推荐与静态预载 100 个工具。Codex 配对样本的总输入减少 **17.2%**，账单减少 **5.5%**（账单变化的 95% 区间为 −12.0% 至 +1.3%，包含零）；Claude Code 分别减少 **39.6%** 和 **21.8%**。合并账单减少 **13.6%**。两个客户端的点估计不是节省范围，更不能当成预算保证。

- **缓存分母**：Codex 推荐组和静态组分别有 85% 和 87% 的输入由缓存提供，并非静态组命中率的上下界。论文按其价格和调用分布估算，工具少于约 25–28 个，或平均每次工具调用搜索超过约 0.63 次时，静态列表更便宜。这是敏感性分析，不能替代本地对照。
- **不要混用实验**：[Cloudflare](https://blog.cloudflare.com/code-mode-mcp/) 的约 1,000 tokens 指接口暴露成本；[Anthropic](https://www.anthropic.com/research/advanced-tool-use) 的 43,588 → 27,297 是复杂研究任务的平均 token 消耗。后者把中间结果留在执行环境，另以一次编排 20 多次调用说明如何减少推理往返。不能从中推导短任务的固定成本增幅或准确率收益。

### 2.2 多工具集合完备召回、分层网关门槛与描述异味

当工具池规模突破百级进入动态检索或网关路由区间时，瓶颈从“单工具匹配”转向**依赖链完备性**与**元数据信噪比**（补充 [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture)）：
- **前置生产者工具漏召回瓶颈**：[Multi-Tool Retrieval Structures（arXiv:2610.41905v1）](https://arxiv.org/html/2610.41905v1) 横评 6 类检索架构发现，传统单步 Top-$K$ 稠密检索在 AppWorld（$k=16$）上的完整工具集召回率不超过 **`9.6%`**（MCP-Bench 上不超过 `35.9%`）。`162/241` 的漏检案例并非漏掉最终执行动作的消费者工具，而是漏掉了用户查询未显式提及、用于获取前置 ID 或句柄的**生产者工具（Producer APIs）**；一旦检索集合完备，下游端到端任务 `21/21` 成功，缺失任一前置工具时仅 `2/39` 成功。引入集合级协同检索器（如 COLT）可在零额外 LLM 调用下将完备率提升至 `32.8%`（AppWorld）与 `58.3%`（MCP-Bench）。
- **工具池大小与注入量不同**：[GatewayBench](https://arxiv.org/html/2610.23449v1) 从 251 个 MCP 服务的 11,118 个工具中抽样，每次最多加入 **1,500 个无关工具**。GPT-5.4 下，噪声从零增至上限时，扁平网关每轮平均用量从 8.3k 增到 233.3k，分层网关从 9.1k 增到 12.6k。另一项对照固定 OpenAI Agents SDK，把 GPT-5.4 换成 GPT-5.1，分层与扁平网关的平均任务成功率分别下降 37.6 和 11.9 个百分点。不能把换模型的差异归因于增加噪声。
- **工具描述的信噪比悖论**：[MCP 工具描述异味审计（arXiv:2602.14878v1）](https://arxiv.org/html/2602.14878v1) 检验 103 个 Server 的 856 个工具后发现 **`97.1%`** 存在描述异味（用途模糊、参数约束缺失或隐含前置依赖）。实验表明补齐清晰的**用途与调用边界（Purpose + Guidelines）**能显著提升任务成功率，但**删去冗长的 Few-shot `Examples` 未引起统计显著退化（$p > 0.20$）**，而不加裁剪地堆砌六维全量长描述反而使模型中位执行步数膨胀 **`+67.46%`**。

### 2.3 紧凑精编 Skill 增益 vs. 运行时自生成负迁移

[SkillsBench（arXiv:2602.12670v4）](https://arxiv.org/html/2602.12670v4) 在 87 个真实任务上执行 9,396 次受控试验，量化了程序性技能层（[agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state)）的收益边界：
- **最佳粒度为 `1–3` 个聚焦模块**：人工精编 Skill 使全样本平均通过率从 `33.9%` 升至 `50.5%`（`+16.6` pp），其中包含具体操作规程与验证检查点的 `1–3` 个紧凑模块增益最高（`+19.0~21.5` pp），而铺陈背景概念的百科全书式长文档几乎无增益（`+0.7` pp），且有 `13/87` 个任务因指令过度死板触发负迁移。`[推论]` 按本地任务验证，不能仅凭模块数预测收益。
- **禁止未经验证的运行时自生成 Skill 闭环**：让模型在任务执行前自行编写并挂载新 Skill，平均通过率相对无 Skill 基线反而下降 **`-8.1~-11.5` 个百分点**——模型容易将未经环境验证的错误前置假设固化为刚性步骤。新沉淀的 Skill 必须经过离线回归门禁复验后方可晋升激活（衔接 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries)）。

### 2.4 A2A v1.0.1 跨代理契约与 `A2ABreak` 形式化安全缺口

当协作跨越组织、云环境或异构框架边界时，[A2A v1.0](https://a2a-protocol.org/latest/whats-new-v1/)（及 [v1.0.1 补丁版](https://github.com/a2aproject/A2A/releases)）将 `spec/a2a.proto` 确立为唯一规范事实源，合并单一多模态 `Part`（`text / raw / url / data`），标准化 `/.well-known/agent-card.json`（支持 RFC 8785 JCS 规范化与 RFC 7515 JWS 签名）及 9 个 `TASK_STATE_*` 生命周期状态（含 `TASK_STATE_INPUT_REQUIRED` 与 `TASK_STATE_AUTH_REQUIRED`）。工程联调须注意两处互操作细节：[A2A Interop](https://agent2agent.info/docs/reference/interoperability/) 提到缺少 `A2A-Version: 1.0` 时可能回退到 `v0.3`，[Task Runtime](https://agent2agent.info/docs/guides/task-runtime/) 涉及 `SubscribeToTask` 的 `GET` / `POST` 差异。这两处是联调线索。`latest` 文档与发布列表不能固定当时的协议文件，具体请求方式需对照目标版本的 `spec/a2a.proto` 和服务端行为。

更重要的是，ACSAC '26 录用的形式化安全审计 [A2ABreak（arXiv:2609.10871v1）](https://arxiv.org/html/2609.10871v1) 对 A2A 37 态有限状态机进行模型检验后，揭示了 **11 类完全符合协议规范却可被利用的设计级漏洞**，要求在网关层额外实施三条防御门禁（深化 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) 与 [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes)）：
1. **`contextId` 归属主体强制绑定**：协议未规定 `contextId` 与发起方身份的强绑定，攻击者若获知或枚举 `contextId` 可向他人活跃多轮上下文注入恶意消息；网关必须维护 `<authenticated_principal, contextId>` 映射并拒绝跨主体复用。
2. **多跳委托链的 RFC 8693 OBO 令牌交换**：`Agent A → Agent B → Agent C` 级联调用时，传输层点对点令牌会丢失原始人类主体身份，导致 `B` 滥用自身全量权限充当困惑副手；跨跳委托必须采用 RFC 8693 On-Behalf-Of 令牌交换，同时保留原始主体 `sub` 与嵌套代理链 `act` 声明，按交集收紧权限。
3. **区分身份签名与能力真实性**：`AgentCard` 的 JWS 签名仅证明“该卡片由对应域名私钥签发”，绝不证明其自报的技能描述无夸大或无投毒；远端返回的 `Message` 与 `Artifact` 必须一律打上外部不可信污点标签。

## 3. `[推论]` 六参数范式选型裁决矩阵

综合上述协议规范与实证阈值，在架构评审时按以下六个可观测参数决定单任务或平台的能力接入栈（与 [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist) 的五维职责路由互补）：

| 参数符号 | 物理定义与度量口径 | 关键判断阈值 | 架构选型动作 |
| :--- | :--- | :--- | :--- |
| **`N_tools`** | 当前角色实际可见的候选工具数 | 以业务负载分组，见 §2.1 | 同任务对比预载与检索，分别检查漏召回、调用频次与成本 |
| **`ΔC_net`** | 同批任务静态方案总账单减动态方案总账单，含检索和重试 | 正值表示动态方案更便宜 | 不只比较成功样本；同时检查完成率、延迟和权限。仅估算定义开销时见 [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture) |
| **中间结果量** | 分页、过滤、聚合产生的明细 | 确定性步骤可合并，模型不必逐条读明细 | 先满足逐次授权、隔离和数据保留要求，再按 [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order) 比较两条完整路径 |
| **`R_set`** | 多步任务对“前置生产者工具 → 下游消费者工具”隐式依赖链的集合完备召回要求 | 存在跨工具 ID/句柄前置依赖 | 禁止仅靠单步扁平 Top-$K$ 相似度截断；须在网关侧声明前置工具依赖边或采用集合级协同检索 |
| **`B_trust`** | 执行环境的租户隔离级别与受监管数据触达范围 | 单租户还是多租户，谁持有凭据，能否按主体审计 | 本地隔离环境可比较 CLI 与精编 Skill。多租户或受监管环境须先满足隔离、授权与审计要求，再评估无状态 MCP 等方案。人数不作为授权阈值 |
| **`D_opaque`** | 协作对象是否跨团队、跨组织或必须隐藏内部提示词、私有记忆与工具拓扑 | 同信任域同 Harness vs. 跨信任域不透明代理 | 同域优先用内建受控 Subagent（见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）；跨域采用 **A2A v1.0.1** 并前置 `contextId` 绑定与 RFC 8693 OBO 网关 |

## 4. 证据边界与不推广事项

- **基准条件绑定**。[Scalekit](https://www.scalekit.com/blog/mcp-vs-cli-use) 的读任务、[长程调用研究](https://arxiv.org/pdf/2610.30157) 与[安全分析](https://stacklok.com/blog/mcp-vs-cli-tools-why-security-changes-the-answer/)采用不同场景。本页没有可复算的成本模型证明第 6 名用户会改变优劣。评估时分别记录调用、重试、部署维护和权限审计成本。
- **核验范围**：2026-12-26 对照 Arcade 表 3、GatewayBench 和厂商原文复核上述成本及规模比较，未复现实验。协议版本仍按原记录读取，尤其应复查 `SubscribeToTask` 文档与 proto 的差异。
- **非执行授权声明**：本对照页仅提供架构选型依据，不自动改变任何现有项目的 CLI 权限、Skill 启用列表、MCP 网关配置或跨代理网络策略。

## Relations

- depends_on: [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [agent-skill-governance-and-reversible-state](/concepts/agent-skill-governance-and-reversible-state), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)
- related: [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [agent-resource-optimization](/concepts/agent-resource-optimization), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes)

