---
title: Agent Security Architecture and Prompt Injection Defense
created: 2026-11-19
updated: 2026-12-26
type: concept
tags:
  - agent
  - architecture
  - governance
  - risk-control
  - mcp
  - verification
sources:
  - https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/
  - https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/
  - https://arxiv.org/abs/2404.13208
  - https://arxiv.org/abs/2406.13352
  - https://arxiv.org/html/2503.18813v2
  - https://arxiv.org/abs/2504.11703
  - https://arxiv.org/abs/2505.23643
  - https://arxiv.org/html/2506.08837v3
  - https://arxiv.org/abs/2510.09023
  - https://arxiv.org/html/2503.03704v5
  - https://arxiv.org/pdf/2609.13889
  - https://arxiv.org/abs/2605.29960
  - https://arxiv.org/html/2606.24322v1
  - https://arxiv.org/abs/2605.05440
  - https://arxiv.org/abs/2608.15888
  - https://arxiv.org/html/2608.15888v1
  - https://arxiv.org/abs/2603.15727
  - https://arxiv.org/html/2603.15727v3
  - https://invariantlabs.ai/blog/mcp-security-notification
  - https://invariantlabs.ai/blog/introducing-mcp-scan
  - https://modelcontextprotocol.io/docs/2026-07-28/tutorials/security/security_best_practices
  - https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization
  - https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/security-considerations
  - https://arxiv.org/html/2610.23449v1
  - https://arxiv.org/html/2609.10871v1
  - https://www.rfc-editor.org/rfc/rfc8693.html
  - concepts/agent-skill-provider-governance-boundary.md
  - concepts/typed-ai-agent-boundaries.md
  - concepts/mcp-stateless-architecture-and-authorization-boundaries.md
  - comparisons/agent-tool-and-interoperability-paradigms.md
status: stable
volatility: medium
verified_at: 2026-11-19
review_by: 2027-03-19
description: 结合 OWASP Agentic Top 10 与致命三角，比较 CaMeL/FIDES/Progent 抗注入边界，覆盖 MCP
  供应链、记忆投毒、ASI07 委托传播及五维安全裁决矩阵。
aliases:
  - agent-security-architecture
  - prompt-injection-defense
  - lethal-trifecta
  - Agent安全架构与抗提示注入
  - 智能体致命三角防御
---

# Agent Security Architecture and Prompt Injection Defense

## Summary

当同一 Agent 既能读不可信内容，又能决定敏感操作时，外部文本可能改变它选择的动作、参数或披露范围。接入工具前，先查清谁能读哪些数据、谁能写入或外发，再在模型外校验每次敏感调用的授权。若工作流必须同时处理私有数据和外部输入，重点检查规划与解析是否隔离，以及数据经过摘要、记忆和委托后是否仍保留来源。

本页作为对抗性安全主维护页，串联 [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary)（PoLA 与 `ScopeGate` 困惑副手拦截）、[typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)（类型化契约与 Code Mode 能力绑定）、[agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)（`ASI05` 执行沙箱与浏览器 HTTP 语义沙箱）、[agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)（部署前注入探针）及 [agent-memory-reflection-planning-pipeline](/concepts/agent-memory-reflection-planning-pipeline) / [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops)（持久记忆边界）。

章节路由：`1. 威胁模型：OWASP Agentic Top 10 与“致命三角”` · `2. 为何模型层与检测层防御不足` · `3. 确定性架构防御：控制流/数据流隔离与六类模式` · `4. MCP 工具供应链与持久记忆投毒边界` · `5. [推论] 生产安全评估与五维安全架构裁决矩阵（E_tri / M_mono / I_iso / S_gui / I_taint）` · `证据边界与不推广事项` · `Relations`

## 1. 威胁模型：OWASP Agentic Top 10 与“致命三角”

### 1.1 系统级风险分类（OWASP Top 10 for Agentic Applications 2026）

[OWASP Top 10 for Agentic Applications 2026](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/) 将自主 Agent 风险归纳为十类（`ASI01`–`ASI10`）：
- **指令与执行劫持**：`ASI01` 目标劫持、`ASI02` 工具滥用、`ASI05` 意外代码执行（RCE）。
- **权限与供应链**：`ASI03` 身份与权限滥用、`ASI04` 工具/MCP/Skill/插件供应链漏洞。
- **状态与群体扩散**：`ASI06` 长期记忆与上下文投毒、`ASI07` 不安全跨代理通信、`ASI08` 级联失效、`ASI09` 人机信任利用、`ASI10` 偏离授权的失控代理（类别非互斥，记忆污染可诱发目标劫持；群体失效见 [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes)）。

### 1.2 致命三角（The Lethal Trifecta）

Simon Willison 的 [The Lethal Trifecta](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/) 指出，同一工作流同时具备**私有数据访问**、**不可信外部输入**与**外部通信外发通道（含带参图片 URL 渲染）**且不可信内容可影响外发结果时，即面临间接注入窃密风险（缺一边仍可能发生越权写入或误导回复）。

`[推论]` **架构降维原则**：安全设计首选在会话或子代理层拆断三要素中的至少一条边；三边必须共存的高敏流须隔离规划器与不可信文本，并在模型外按来源、目的地与允许披露字段白名单独立授权（仅固化计划不等于授权运行期实参）。

## 2. 为何模型层与检测层防御不足

- **指令层级的概率性边界**：OpenAI [*The Instruction Hierarchy*（Wallace 等，2024）](https://arxiv.org/abs/2404.13208) 训练 `system > user > third-party/tool` 优先级提升了静态鲁棒性，但仍属权重内概率偏好而非硬性访问控制。
- **自适应评测的差异**。[Nasr 等（2025）](https://arxiv.org/abs/2510.09023)评测了 12 种针对越狱或提示注入的防御。多数防御原先报告的攻击成功率（ASR）接近零，在作者的自适应评测中，多数防御的 ASR 超过 `90%`。两项描述都针对多数样本，不能推出全部 12 种防御曾达近零 ASR，或任何新系统都有这样的失败率。

**[推论]** 检测器可告警或拦截可疑请求。对有副作用的工具，即使检测器漏报，执行层也应独立校验动作、目的地和实际参数，阻止超出授权的调用。

## 3. 确定性架构防御：控制流/数据流隔离与六类模式

### 3.1 CaMeL：控制流/数据流分离与能力安全

[CaMeL（Debenedetti 等，2025，v2，§3、§5）](https://arxiv.org/html/2503.18813v2)假设用户请求可信且记忆未受污染。特权模型依据请求和工具接口生成受限程序，隔离模型负责解析不可信内容。解释器追踪变量来源和允许读取者，每次调用前检查实参与依赖。严格模式还记录分支条件和循环对象带来的依赖。策略未覆盖的动作、摘要失真和已执行操作的回滚仍需单独处理。

[AgentDojo 原论文](https://arxiv.org/abs/2406.13352)介绍了 97 个用户任务和 629 个安全用例。解读 [CaMeL §6、图 9 与附录 B 表 2–4](https://arxiv.org/html/2503.18813v2)时，按其自身实验分别看三项指标。下列数据固定为 o3 High。

| 指标 | 原生工具调用 | CaMeL |
| :--- | ---: | ---: |
| 无攻击时完成用户任务的比例 | 84.5% | 77.3% |
| 受攻击时完成用户任务的比例 | 79.0% | 79.8% |
| 949 次攻击评测中攻击成功的次数 | 11 | 0（启用安全策略） |

`77.3%` 反映良性任务效用。未观察到攻击成功的结果仅适用于该模型、策略和评测集。论文 §6.2.2 说明策略拒绝可能需要用户另行确认，§9 讨论了审批疲劳与侧信道风险。

**[推论]** 可将 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 的沙箱和凭据隔离、CaMeL 来源追踪、[agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary) 的 `ScopeGate` 目的地、金额与幂等校验组合使用。

### 3.2 六类抗提示注入架构模式选型

[Beurer-Kellner 等（2025，v3，图 1–6）](https://arxiv.org/html/2506.08837v3)归纳了六种模式。选型时先定位不可信数据能影响哪一步。

| 架构模式 | 核心隔离机制 | 安全保证边界 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **Action-Selector** | 请求映射到预定义动作，工具输出不回流 | 切断工具输出影响后续动作的路径，仍需检查初始请求和动作权限 | 无需多步结果推理的固定任务 |
| **Plan-Then-Execute** | 依可信指令先固化调用序列，工具输出不可改计划 | 保控制流完整性（CFI），仍需防实参篡改 | 步骤预知的流水线（见 [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order)） |
| **LLM Map-Reduce** | 分别隔离处理各文档，用抗异常输入的确定性程序汇总，或限定交给汇总模型的输出类型 | 单份文档仍可能被误分类，汇总结果不能直接授予操作权限 | 批量文档筛选与受限字段提取 |
| **Dual LLM** | 特权模型只引用隔离解析器的结果，由编排器在调用时取值 | 原文不进入特权上下文，引用的实际值仍需授权检查 | 需同时读写外部内容与调工具的助手 |
| **Code-Then-Execute** | 特权 LLM 生成程序交隔离执行层运行并按需调无权解析器 | 固定程序不约束运行期数据流，须配参数策略 | 含循环过滤与跨工具编排的任务 |
| **Context-Minimization** | 查询完成后在下游阶段前剔除原始输入或不可信片段 | 削弱早期直接或粘贴注入的跨阶段残留 | 客服报价与分阶段受限转译 |

### 3.3 动态权限控制与双格信息流控制（FIDES / Progent 与 CaMeL / ScopeGate 对照）

- **FIDES（双格 IFC）**：[Costa、Köpf、Russinovich 等（2025，arXiv:2505.23643）](https://arxiv.org/abs/2505.23643) 在规划器追踪**机密性 + 完整性**双标签并配合不可信变量选择性隐藏（Selective Hiding）与隔离查询，在 [AgentDojo](https://arxiv.org/abs/2406.13352) 上平衡覆盖度与安全保证。
- **Progent（SMT 单调权限收紧）**：[Shi、Song 等（2025/2026 v3，arXiv:2504.11703）](https://arxiv.org/abs/2504.11703) 将工具与参数权限表示为符号规则，每次运行期策略更新经 **SMT 求解器判定**：权限收紧自动生效、权限扩张须显式人工审批，保证无审批下动作空间**单调收紧（Monotonic Confinement）**（已在 LangChain 与 OpenAI Agents SDK 验证）。

| 防御范式 | 强制层 | 策略可变性 | 核心安全不变量与主要代价 |
| :--- | :--- | :--- | :--- |
| **CaMeL** | 双 LLM + 自定义解释器 | 预定义能力策略 | 控制/数据流分离 + 污点传播；需改造执行引擎 |
| **FIDES** | 规划器双格 IFC + 隔离查询 | 预定义机密/完整性策略 | 双标签追踪 + 选择性隐藏；依赖准确标签标注 |
| **Progent** | 工具拦截层 + SMT 校验 | 初始生成 + 运行期受控更新 | 无审批仅单调缩小动作空间；依赖初始策略质量 |
| **`ScopeGate`**（[agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary)） | 副作用出口 PDP/PEP | 带外固定配置 | 带外策略不变 + 逐次参数/金额/幂等校验；不追踪多跳污点 |

## 4. MCP 工具供应链与持久记忆投毒边界

### 4.1 MCP 协议与工具元数据攻击面

[Invariant Labs](https://invariantlabs.ai/blog/mcp-security-notification) 与 [MCP-Scan](https://invariantlabs.ai/blog/introducing-mcp-scan)讨论了工具描述投毒、批准后静默变更（Rug Pull）与跨服务器遮蔽。接入时应分别检查身份、执行环境和工具元数据。完整授权流程见 [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries)。

- **授权目标与响应。** 采用 [MCP 2026-07-28 的 HTTP 授权流程](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization)时，客户端在授权和令牌请求中都须用 RFC 8707 的 `resource` 指定目标服务器。资源服务器须验证令牌确实签发给自己，禁止令牌透传。授权服务器应在响应中返回 `iss`。客户端须将收到的 `iss` 与事先记录的可信签发者逐字比较，不符即拒绝。声明支持却缺失 `iss` 时须拒绝，未声明且未返回时可继续。
- **授权码保护。** [MCP 授权安全要求（Authorization Code Protection）](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/security-considerations)要求 MCP 客户端实现 PKCE，授权前通过授权服务器元数据确认支持，技术上能用 `S256` 时必须使用。无论采用 OAuth 元数据还是 OpenID Connect 发现，缺少 `code_challenge_methods_supported` 都必须停止。提供 OpenID Connect 发现的授权服务器须声明该字段。
- **状态句柄与用户同意。** [MCP 安全实践（2026-07-28）](https://modelcontextprotocol.io/docs/2026-07-28/tutorials/security/security_best_practices)禁止把持有状态句柄视为身份认证。实施授权的服务器须逐请求验证，建议在服务端将句柄绑定到已认证主体，`<user_id>:<handle>` 只是键设计示例。MCP 代理须按用户记录已批准的 `client_id`。使用静态客户端 ID 转接第三方授权时，须先为每个动态注册的客户端取得用户同意。
- **本地执行。** 同一指南要求一键配置本地服务器时展示完整命令和参数、说明风险、取得明确同意并允许取消。`stdio` 只提供传输，另建议用沙箱限制文件系统与网络访问。
- **[推论] 元数据变更。** 未验证来源的 `readOnlyHint` 不能免除授权。记录已批准的工具描述与参数模式，变化时重新审核。仅固定 Schema 无法发现服务端实现变更。

[GatewayBench（v1，§5、表 2–3、图 4）](https://arxiv.org/html/2610.23449v1)对七个网关做单次评测。**未添加噪声工具**时，OpenAI Agents SDK 搭配 GPT-5.4，扁平与分层网关的平均间接注入 ASR 分别为 `47.2%` 和 `30.9%`，良性任务完成率为 `87.2%` 和 `85.1%`。添加 1,500 个无关工具后，表 3 给出的是良性完成率（`83.3%` 和 `85.6%`）。图 4 另用 OpenClaw 和 GPT-5.1 区分工具注入与环境注入，后者未呈现同样的架构差距。网关选型见 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)，日志输入的处理见 [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response)。

### 4.2 持久记忆与经验固化投毒（MINJA / PMPA / MemPoison / TMA-NM）

- **仅查询交互投毒。** [MINJA（v5，§1）](https://arxiv.org/html/2503.03704v5)不要求直接写数据库。在三个 Agent、四类受害者与目标配对的实验中，恶意记录注入率平均为 `98.2%`，诱发恶意推理步骤的比例平均为 `76.8%`。后一指标未测量外部操作越权率。
- **无直接交互 Harness 投毒（[PMPA，2026-09，arXiv:2609.13889](https://arxiv.org/pdf/2609.13889)）**：仅在外部良性源嵌入指令，于 OpenClaw 与 Claude Code 上测得注入成功率（ISR）/ 跨会话触发泄露率（C-ASR）达 **`73.7% / 55.5%`** 与 **`66.9% / 81.7%`**。ISR 以注入试验为分母；C-ASR 以跨会话试验为分母，衡量已存规则触发泄露，不是一次外部输入最终导致泄露的概率。
- **选择性记忆。** [MemPoison（CCS 2026）](https://arxiv.org/abs/2605.29960)在包含选择性提取和改写的记忆系统中测得最高 ASR 为 `0.95`。这是受测配置的峰值，不能据此推断所有离线记忆整理流程的效果。
- **写入时绑定来源。** [TMA-NM（v1，§III、定理 3、表 I–III）](https://arxiv.org/html/2606.24322v1)分析了摘要丢失来源、可信工具回显和伪多源印证。系统按已认证的写入通道记录来源。带有不可信输入的摘要、工具返回值继续继承该限制。若高风险操作依赖不可信记录，需要独立可信主体按策略印证，或取得绑定本次操作的授权。
  - **形式化范围。** 作者在 3 个槽位、至多 2 个会话、2 个独立可信主体印证的模型中，用 TLC 检查了 3,270 个可达状态。参数无关性另由作者手工论证。
  - **实验范围。** 统一实验中，三种来源洗白通道的平均 ASR 在内容评分和基于能力的信息流控制下均为 `68%`，在谱系基线下为 `47%`。另一项跨模型实验汇总八个模型，TMA-NM 观察到 `0/4,032` 次攻击成功，任务效用 `95.9%`，与无防御基线相同。结果依赖写入通道标注可靠，不涵盖跨代理共享记忆、纯回答偏置或可信工具失陷。

`[推论]` **记忆抗投毒门禁**：外部不可信输入轨迹未鉴权前禁自动写入持久记忆或活跃 Skill（衔接 [agent-memory-reflection-planning-pipeline](/concepts/agent-memory-reflection-planning-pipeline)、[agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops)、[agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)）；召回记录保留来源等级并去特权化，多租户键严格按主体隔离（基准对照见 [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks)）。

### 4.3 多智能体委托授权传播与自我复制蠕虫（`ASI07`）

- **授权传播三难题**：[Tallam（2026-05，arXiv:2605.05440）](https://arxiv.org/abs/2605.05440) 指出跨代理**传递委托、聚合推断与时效有效性**不可归约为提示注入或传统 RBAC/ABAC，无攻击者时普通工作流亦会触发传播失效。
- **委托链与跨步授权。** [Bounded Agents / APC（v1，定理 4.6、4.8）](https://arxiv.org/html/2608.15888v1)区分了两个保证。在逐跳限制范围和预算、继承已消耗预算、由基础设施一致评定资源影响的前提下，可达的最大影响范围不随委托扩大。要保证同一会话的已准入动作不能组合出禁止结果，还需限制集完备并串行准入。
  - 表 10 汇总的 3,154 个评测实例包含重叠的任务。表 8 模拟模型失陷（Claude Haiku 4.5），在 AgentDojo 上测试了 609 个任务与注入配对，四个领域的外泄 ASR 从 `75–100%` 降至 `0%`，仍有破坏和操纵成功的案例。表 7 另用 Claude Sonnet 4.6 在 949 对上测用户任务完成率，严格拒绝待批操作时比基线低 13.9 个百分点，模拟部分人工审批时低 8.6 个百分点。
- **跨代理持久化风险。** [AgentWorm（v3，表 II、VII、X）](https://arxiv.org/html/2603.15727v3)在受控 OpenClaw 环境中进行 2,250 次试验，综合 ASR 为 `63%`，另在 Hermes Agent 上做了迁移实验。作者还分析了 2026-04-27 公开索引的配置，其中 82 份可解析，14 份被归为活跃部署，这 14 份均未启用所测沙箱。公开配置样本不足以推断所有部署的防护状态或实际感染率。

**[推论]** 参考 [A2ABreak（v1，§VIII）](https://arxiv.org/html/2609.10871v1)的威胁分析，把 `contextId` 与已认证主体绑定，隔离 `AgentCard` 中未经核实的能力声明，在模型外检查委托范围和跨步禁止组合。禁止入站消息改写核心配置或未经审批跨节点转发。论文将协议级防护的设计与验证列为后续工作。

若采用 OAuth 令牌交换并以 JWT 表达委托，[RFC 8693 §4.1](https://www.rfc-editor.org/rfc/rfc8693.html)区分主体（顶层 `sub`）与当前代理人（最外层 `act`）。嵌套的历史代理人只供追溯，不参与访问控制决策。编排与互操作详见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns) 和 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)。

## 5. `[推论]` 生产安全评估与五维安全架构裁决矩阵（`E_tri / M_mono / I_iso / S_gui / I_taint`）

结合 [AgentDojo](https://arxiv.org/abs/2406.13352) 与 [The Attacker Moves Second](https://arxiv.org/abs/2510.09023)，评估时分开记录良性任务完成率、受攻击任务完成率和攻击目标达成率。核对工具轨迹与最终状态，注明样本、模型、策略和用户审批如何处理。若系统连良性任务都难以完成，低 ASR 也可能来自能力损失。部署前验证见 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)。下表用于检查权限变更，各项目按风险设定标准。

| 参数符号 | 检查层与治理维度 | 最小工程门禁（Security Architecture Gate） | 违背退化与处置动作 |
| :--- | :--- | :--- | :--- |
| $E_{\text{tri}}$ | **致命三角暴露度** | 会话/子代理层优先拆断“私有数据 × 不可信输入 × 外发通道”至少一边；三边共存时强制规划/解析隔离（CaMeL / FIDES / Dual LLM）+ 出口目的地与字段白名单 | 若外部文本能改变敏感数据的去向，隔离解析并收紧出口白名单 |
| $M_{\text{mono}}$ | **单调权限收敛与委托闭包** | 策略更新未经审批不得扩权（Progent）。委托须满足 $P_{\text{child}} \subseteq P_{\text{parent}}$ 并继承已用预算（APC）。在模型外分别校验同会话的禁止组合和每次调用实参 | 子代理重置预算或跨步拼装越权。核对累计用量、限制集覆盖和串行准入 |
| $I_{\text{iso}}$ | **执行沙箱与凭据边界（`ASI05`）** | 不可信代码与宿主机内核隔离，明文密钥驻留沙箱外代理层，MCP 工具元数据哈希固定且高危动作前置审批（[agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)、[agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries)） | 沙箱逃逸、Rug Pull 或环境变量凭据遭注入外泄；升级强隔离运行时并外移凭据 |
| $S_{\text{gui}}$ | **浏览器与 GUI 动作语义中介** | 鉴权会话不以裸点击/视觉判断作安全边界，高危写端点在协议语义层实施最小授权与无鉴权浏览隔离（见 [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)） | 视觉/DOM 间接注入劫持已登录账户越权操作；拆分浏览上下文并对写操作前置确认 |
| $I_{\text{taint}}$ | **跨会话与跨节点防洗白** | 摘要或工具转述不能自行提高来源的授权等级。对长期记忆、核心配置与活跃 Skill 分别检查写入权限，阻断自动转发环 | 持久记忆投毒或 AgentWorm 配置驻留扩散；阻断不可信轨迹改写核心配置/活跃规则 |

## 证据边界与不推广事项

- 效果数字限于各论文的模型、数据与评测协议。授权模型的证明还受各自前提约束，不能替代实际系统对策略覆盖、来源标注和执行边界的核查。
- 2026-11-24 增补的 5 篇预印本（[FIDES](https://arxiv.org/abs/2505.23643)、[Progent](https://arxiv.org/abs/2504.11703)、[Authorization Propagation](https://arxiv.org/abs/2605.05440)、[Bounded Agents / APC](https://arxiv.org/abs/2608.15888)、[AgentWorm](https://arxiv.org/abs/2603.15727)）核对公开 arXiv 摘要页，2026-11-25 增补的 [GatewayBench](https://arxiv.org/html/2610.23449v1) 与 [A2ABreak](https://arxiv.org/html/2609.10871v1) 核对公开 HTML 正文，均未本地复现实验且不刷新页面级 `verified_at`；[OWASP 2026](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/) 与 [MCP 规范](https://modelcontextprotocol.io/docs/2026-07-28/tutorials/security/security_best_practices) 落地时须复核当前 SDK 行为。本页不构成对现有运行时、MCP 或沙箱配置的自动修改授权。

## Relations

- depends_on: [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)
- related: [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation), [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [agent-memory-reflection-planning-pipeline](/concepts/agent-memory-reflection-planning-pipeline), [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms), [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response)

