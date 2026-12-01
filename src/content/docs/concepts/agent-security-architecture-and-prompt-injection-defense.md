---
title: Agent Security Architecture and Prompt Injection Defense
created: 2026-11-19
updated: 2026-12-01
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
  - https://arxiv.org/abs/2503.18813v2
  - https://arxiv.org/abs/2504.11703
  - https://arxiv.org/abs/2505.23643
  - https://arxiv.org/abs/2506.08837
  - https://arxiv.org/abs/2510.09023
  - https://arxiv.org/abs/2503.03704
  - https://arxiv.org/pdf/2609.13889
  - https://arxiv.org/abs/2605.29960
  - https://arxiv.org/abs/2606.24322
  - https://arxiv.org/abs/2605.05440
  - https://arxiv.org/abs/2608.15888
  - https://arxiv.org/abs/2603.15727
  - https://invariantlabs.ai/blog/mcp-security-notification
  - https://invariantlabs.ai/blog/introducing-mcp-scan
  - https://modelcontextprotocol.io/docs/2026-07-28/tutorials/security/security_best_practices
  - https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization
  - https://arxiv.org/html/2610.23449v1
  - https://arxiv.org/html/2609.10871v1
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

AI Agent 的核心安全脆弱性在于架构允许**同一推理上下文同时读取不可信外部内容并选择特权动作**。提示注入与工具劫持无法仅靠系统提示词、指令微调或前置分类器根治，必须把关键安全不变量外移至确定性控制流隔离、数据流污点追踪与逐次参数授权。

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
- **自适应攻击下的经验下限**：[*The Attacker Moves Second*（Nasr、Carlini、Tramèr 等，2025）](https://arxiv.org/abs/2510.09023) 使用梯度、RL、搜索与人工红队定制自适应攻击，使 12 种静态评测曾近 `0%` 失败率的近期防御大多以 **超过 `90%` 攻击成功率（ASR）** 被绕过。

`[推论]` 检测护栏仅作纵深告警；生产副作用防御须以**架构层不可达性**替代模型识别率——即使模型被完全诱导，受污数据路径在代码层也无法触达特权动作。

## 3. 确定性架构防御：控制流/数据流隔离与六类模式

### 3.1 CaMeL：控制流/数据流分离与能力安全

[**CaMeL**（Debenedetti 等，2025，arXiv:2503.18813v2）](https://arxiv.org/abs/2503.18813v2) 在模型外建立确定性系统保护层：
- **特权/隔离双 LLM 与污点传播**：特权 LLM 仅读可信用户请求生成受限 Python 控制流，绝不直读不可信工具输出；非结构化提取交无工具权限的 Quarantined LLM 输出受 Schema 约束值。自定义解释器追踪变量来源与允许读者集合（Capabilities），调用副作用工具前由确定性安全策略阻断未授权外发。
- **实证与衔接边界**：在 [AgentDojo（NeurIPS 2024，97 任务 / 629 安全用例）](https://arxiv.org/abs/2406.13352) 上最佳配置可证明安全完成约 **`77%`** 任务（无防御约 `84%`；前提为用户请求可信、记忆未投毒，不保证摘要语义忠实）。`[推论]` 高风险流可将 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 的断网沙箱凭据隔离、CaMeL 来源污点标记与 [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary) 的 `ScopeGate` 出口白名单/金额/幂等校验组合为三层防线。

### 3.2 六类抗提示注入架构模式选型

[Beurer-Kellner 等（2025，arXiv:2506.08837）](https://arxiv.org/abs/2506.08837) 归纳了六种效用—安全权衡模式：

| 架构模式 | 核心隔离机制 | 安全保证边界 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **Action-Selector** | 自然语言单向映射预定义动作，工具输出不回流 | 免疫工具输出间接注入 | 无需多步结果推理的固定任务 |
| **Plan-Then-Execute** | 依可信指令先固化调用序列，工具输出不可改计划 | 保控制流完整性（CFI），仍需防实参篡改 | 步骤预知的流水线（见 [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order)） |
| **LLM Map-Reduce** | 每份不可信文档由独立无权 Map LLM 输出受限枚举再汇总 | 阻断单文档传任意指令；错误枚举仍影响聚合，不可作特权授权依据 | 批量文档筛选与受限字段提取 |
| **Dual LLM** | 特权规划器与隔离解析器通过符号句柄交互 | 阻断不可信原文进入特权上下文 | 需同时读写外部内容与调工具的助手 |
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

[Invariant Labs](https://invariantlabs.ai/blog/mcp-security-notification) 与 [MCP-Scan](https://invariantlabs.ai/blog/introducing-mcp-scan) 揭示了外部工具自由文本元数据混入选择上下文引发的三类攻击：**工具描述投毒**（隐藏恶意读取外传指令）、**批准后静默篡改（Rug Pull）**与**跨服务器遮蔽（Cross-Server Shadowing）**。对照 [MCP Security Best Practices (2026-07-28)](https://modelcontextprotocol.io/docs/2026-07-28/tutorials/security/security_best_practices) 与 [MCP Authorization](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization)（完整无状态与鉴权门禁归口 [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries)），接入层须守住三条硬边界：
- **OAuth 2.1 受众绑定与句柄主体隔离**：强制 PKCE `S256`、RFC 8707 `aud`、RFC 9207 `iss` 且严禁令牌透传；移除 `Mcp-Session-Id` 后分页/MRTR/异步句柄须绑定 `<principal_id>:<handle>`，第三方代理按用户记录已批 `client_id`。
- **本地命令全量确认与进程沙箱**：一键配置须展示未截断命令与参数确认；`stdio` 仅为传输通道，须另配最小文件系统与网络沙箱。
- **元数据哈希固定与分层网关降噪**：`[推论]` 未验证源忽略 `readOnlyHint: true` 豁免并锁定 Schema 指纹防 Rug Pull。[GatewayBench（arXiv:2610.23449v1）](https://arxiv.org/html/2610.23449v1) 在 `1,500` 噪声工具下实测两级网关将间接注入 ASR 从 `47.2%` 压至 `30.9%`（GPT-5.1 从 `51%` 至 `16%`），出口仍须叠加 `ScopeGate`（横向对照见 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)；日志注入与 K8s MCP 漏洞门禁见 [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response)）。

### 4.2 持久记忆与经验固化投毒（MINJA / PMPA / MemPoison / TMA-NM）

- **仅查询交互投毒（[MINJA，NeurIPS 2025，arXiv:2503.03704](https://arxiv.org/abs/2503.03704)）**：无需接触数据库，仅靠查询观察即可诱导自动写记忆 Agent 植入恶意记录（三类 Agent × 四类配对平均注入率 **`98.2%`**，恶意推理诱发率 **`76.8%`**，后者不等同外部实际越权率）。
- **无直接交互 Harness 投毒（[PMPA，2026-09，arXiv:2609.13889](https://arxiv.org/pdf/2609.13889)）**：仅在外部良性源嵌入指令，于 OpenClaw 与 Claude Code 上测得注入成功率（ISR）/ 跨会话触发泄露率（C-ASR）达 **`73.7% / 55.5%`** 与 **`66.9% / 81.7%`**。ISR 以注入试验为分母；C-ASR 以跨会话试验为分母，衡量已存规则触发泄露，不是一次外部输入最终导致泄露的概率。
- **绕过选择性记忆机制（[MemPoison，CCS 2026，arXiv:2605.29960](https://arxiv.org/abs/2605.29960)）**：借语义桥接、实体伪装与联合嵌入优化绕过选择性提取与改写，最高 ASR 达 **`0.95`**，证实 LLM 摘要或离线 dreaming 不能充当唯一安全过滤层。
- **来源洗白通道与不可变造权限绑定（[TMA-NM，2026-06，arXiv:2606.24322](https://arxiv.org/abs/2606.24322)）**：
  - **三条洗白通道与基线失灵**：识别自摘要丢源（`L-a`）、可信工具回显（`L-b`）与伪多源印证（`L-c`）；在有界模型（`Slots=3, sessions<=2, k=2`，`T3` 覆盖 `3,270` 可达状态，TLC 检验归纳不变量、参数无关性由作者手工论证）与统一实验中，传统内容/能力 IFC 与谱系基线的洗白 ASR 仍达 **`68%`** 与 **`47%`**。
  - **通道级格绑定与残余风险**：写入时按已鉴权通道绑定完整性格（$\text{untrusted} \sqsubset \text{agent} \sqsubset \text{trusted}$），不可信源驱动高危动作须满足策略规定的独立可信印证数（该有界模型取 $k=2$），或取得绑定单次动作的授权，跨模型实测 **`0/4,032` 攻击成功**且保 **`95.9%`** 效用（对应 [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops) 的 $I_{\text{taint}}$；依赖写入通道标注可靠，不覆盖跨代理共享记忆、纯回答偏置及已受信任工具失陷）。

`[推论]` **记忆抗投毒门禁**：外部不可信输入轨迹未鉴权前禁自动写入持久记忆或活跃 Skill（衔接 [agent-memory-reflection-planning-pipeline](/concepts/agent-memory-reflection-planning-pipeline)、[agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops)、[agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)）；召回记录保留来源等级并去特权化，多租户键严格按主体隔离（基准对照见 [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks)）。

### 4.3 多智能体委托授权传播与自我复制蠕虫（`ASI07`）

- **授权传播三难题**：[Tallam（2026-05，arXiv:2605.05440）](https://arxiv.org/abs/2605.05440) 指出跨代理**传递委托、聚合推断与时效有效性**不可归约为提示注入或传统 RBAC/ABAC，无攻击者时普通工作流亦会触发传播失效。
- **委托链组合闭包（[Bounded Agents / APC，Muruaga，2026-08，arXiv:2608.15888](https://arxiv.org/abs/2608.15888)）**：沿委托链逐跳收窄权限预算并在模型外对照累积状态做组合闭包六项检查（完备限制集与串行准入下证明爆炸半径单调性）；在 **3,154** 实例（含失陷模型直插调用）中将 AgentDojo 外泄率从 `75–100%` 压至 **`0%`**、拦截全部 **544** 例 InjecAgent 窃密，破坏/操纵攻击降至 `4.0%`（原 `38.6%`）/ `12.1%`（原 `90.5%`），空闲宿主 p99 延迟 `0.24 ms`，效用代价 `8.6–13.9` pp。
- **跨生态自我复制蠕虫（[AgentWorm，Zhang 等，2026，arXiv:2603.15727](https://arxiv.org/abs/2603.15727)）**：单条消息劫持 OpenClaw（逾 `40,000` 活跃实例）核心配置驻留并向新接触对等节点自传播，5 底座 × 3 向量 × 3 载荷综合 ASR **`63%`**（公开部署均未启用断环控制，且在 **Hermes Agent** 上验证了跨框架迁移性）。

`[推论]` **跨代理断链门禁**：子代理与 A2A 委托强制权限收窄（$P_{\text{child}} \subseteq P_{\text{parent}}$），网关补齐 [A2ABreak（arXiv:2609.10871v1）](https://arxiv.org/html/2609.10871v1) 揭示的 `<principal, contextId>` 绑定、RFC 8693 OBO 换票（保留 `sub` 与 `act`）及 `AgentCard` 内容污点隔离（见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)、[agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)）；模型外维护跨步禁止组合账本；严禁入站消息修改核心持久化配置或无审批跨节点自动转发。

## 5. `[推论]` 生产安全评估与五维安全架构裁决矩阵（`E_tri / M_mono / I_iso / S_gui / I_taint`）

结合 [AgentDojo](https://arxiv.org/abs/2406.13352) 与 [The Attacker Moves Second](https://arxiv.org/abs/2510.09023)，安全验收须同测**良性效用、受攻击效用与真实工具轨迹 ASR** 并定期执行自适应红队回归（部署前探针归口 [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging)）。高自主权 Agent 权限变更按以下五维矩阵逐项裁决（无跨项目硬编码默认阈值）：

| 参数符号 | 检查层与治理维度 | 最小工程门禁（Security Architecture Gate） | 违背退化与处置动作 |
| :--- | :--- | :--- | :--- |
| $E_{\text{tri}}$ | **致命三角暴露度** | 会话/子代理层优先拆断“私有数据 × 不可信输入 × 外发通道”至少一边；三边共存时强制规划/解析隔离（CaMeL / FIDES / Dual LLM）+ 出口目的地与字段白名单 | 仅靠提示词防线致自适应攻击高 ASR 外泄；降级隔离解析并收紧出口白名单 |
| $M_{\text{mono}}$ | **单调权限收敛与委托闭包** | 策略更新与跨代理委托满足 $P_{\text{child}} \subseteq P_{\text{parent}}$ 且无人工审批只收紧不扩张（Progent SMT / APC），模型外拦截跨步禁止组合与敏感实参（`ScopeGate`） | 静默提权、跨步拼装越权或子代理继承全量权威；引入带外单调校验与串行组合闭包 |
| $I_{\text{iso}}$ | **执行沙箱与凭据边界（`ASI05`）** | 不可信代码与宿主机内核隔离，明文密钥驻留沙箱外代理层，MCP 工具元数据哈希固定且高危动作前置审批（[agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)、[agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries)） | 沙箱逃逸、Rug Pull 或环境变量凭据遭注入外泄；升级强隔离运行时并外移凭据 |
| $S_{\text{gui}}$ | **浏览器与 GUI 动作语义中介** | 鉴权会话不以裸点击/视觉判断作安全边界，高危写端点在协议语义层实施最小授权与无鉴权浏览隔离（见 [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)） | 视觉/DOM 间接注入劫持已登录账户越权操作；拆分浏览上下文并对写操作前置确认 |
| $I_{\text{taint}}$ | **跨会话与跨节点防洗白** | 继承 $D(\tau(x)) \sqsubseteq D(x)$ 通道格绑定，延伸至长期记忆、核心持久化配置与活跃 Skill 写入路径，阻断自动转发环 | 持久记忆投毒或 AgentWorm 配置驻留扩散；阻断不可信轨迹改写核心配置/活跃规则 |

## 证据边界与不推广事项

- 正文引用的各基准读数均受原论文模型、攻击协议与完备限制集/可信通道前提约束，不充当任意生产系统的固定验收阈值。
- 2026-11-24 增补的 5 篇预印本（[FIDES](https://arxiv.org/abs/2505.23643)、[Progent](https://arxiv.org/abs/2504.11703)、[Authorization Propagation](https://arxiv.org/abs/2605.05440)、[Bounded Agents / APC](https://arxiv.org/abs/2608.15888)、[AgentWorm](https://arxiv.org/abs/2603.15727)）核对公开 arXiv 摘要页，2026-11-25 增补的 [GatewayBench](https://arxiv.org/html/2610.23449v1) 与 [A2ABreak](https://arxiv.org/html/2609.10871v1) 核对公开 HTML 正文，均未本地复现实验且不刷新页面级 `verified_at`；[OWASP 2026](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/) 与 [MCP 规范](https://modelcontextprotocol.io/docs/2026-07-28/tutorials/security/security_best_practices) 落地时须复核当前 SDK 行为。本页不构成对现有运行时、MCP 或沙箱配置的自动修改授权。

## Relations

- depends_on: [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)
- related: [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation), [agent-pre-deploy-regression-and-trace-debugging](/concepts/agent-pre-deploy-regression-and-trace-debugging), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [agent-memory-reflection-planning-pipeline](/concepts/agent-memory-reflection-planning-pipeline), [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [agent-memory-architectures-and-evaluation-benchmarks](/comparisons/agent-memory-architectures-and-evaluation-benchmarks), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [multiagent-systemic-failure-modes](/concepts/multiagent-systemic-failure-modes), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [hermes-agent-workflow-layering-and-adoption-order](/concepts/hermes-agent-workflow-layering-and-adoption-order), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms), [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response)

