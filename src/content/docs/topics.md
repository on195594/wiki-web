---
title: Wiki Topic Index
created: 2026-11-06
updated: 2026-12-29
type: meta
status: current
---

# Wiki Topic Index

[返回任务导航](/)。本页集中维护正式知识页的分类清单与摘要；具体结论、适用范围和证据以正文为准。摘要保持一两句可扫读，但证据限定语（如“只限”“待核实”“仅依据”）不得为压缩字数删除。

> Last updated: 2026-12-29 | Indexed pages: 145

## Entities
当前无在维护实体页（公网可直接检索的产品与框架文档直接核对官方源，不在库内重复维护镜像）。

## Concepts

### 1. 智能体架构、边界与运行时 (Agent Architecture, Boundaries & Runtime)
- [Agent Development Lifecycle](/concepts/agent-development-lifecycle) — Agent 开发生命周期（Build → Test → Deploy → Monitor）与横切治理：防范隐性技术债、阶段交接与规则重基线。
- [Agent 生产级 Harness 与云端运行时边界](/concepts/agent-production-harness-and-cloud-runtime-boundaries) — 对照重放与快照、等待成本和版本钉扎，说明长程任务的授权复核、幂等对账及 PR 控制；薄宿主小节链接跨端研究选型。
- [Agent Harness 搜索正则化](/concepts/agent-harness-search-regularization) — 约束 Harness 候选搜索与采纳：结合 RRSI 两侧正则化对照、模型换代支架半衰期、仓库级渐进披露及防污染留出集检验迁移；RRSI 数值只限其评测条件。
- [Agent Resource Optimization](/concepts/agent-resource-optimization) — 预算与能力约束下的资源优化：整数规划、跨模型路由、前缀 KV-Cache 经济学与按步推理深度路由；按合格交付分列机器成本与人的协调时间。
- [Agent Security Architecture and Prompt Injection Defense](/concepts/agent-security-architecture-and-prompt-injection-defense) — 结合 OWASP Agentic Top 10 与致命三角，比较抗提示注入边界、MCP 供应链、记忆投毒与跨代理委托防御。
- [Agent Execution Sandboxing and Browser Isolation](/concepts/agent-execution-sandboxing-and-browser-isolation) — 代码执行隔离谱系（容器 / V8 / Wasmtime / gVisor 快照恢复 / microVM）、网络层出口授权与代理凭据困惑副手边界，以及浏览器视觉注入与非 Sitemap 防御。
- [Agentic Programming as System Engineering](/concepts/agentic-programming-system-engineering) — 以确定性宿主状态机包裹有界随机推理算子，路由持久化重放、幂等对账、追踪、取消背压、严格解析与执行沙箱/GUI 隔离六项契约。
- [AI Agent Human Outcome Design Principle](/concepts/ai-agent-human-outcome-design-principle) — 用分阶段实验验证用户收益，以证据重叠校准人机信任。结合中断成本和跨任务注意力预算，区分主动提议与约定交付；区分判断与协调开销，按任务状态分级通知。
- [AI Agent Tool Selection Architecture](/concepts/ai-agent-tool-selection-architecture) — 区分工具发现与执行控制，分别估算候选召回、首轮选择和实际回退费用。
- [AI Assistance, Cognitive Substitution, and Skill Formation](/concepts/ai-assistance-cognitive-substitution-and-skill-formation) — 结合自动化讽刺与认知投降实证，区分即时辅助增益、撤除后独立技能保持与持续委派中的责任边界。
- [AI Assumption Challenger Before Execution](/concepts/ai-assumption-challenger-before-execution) — 在复杂方案执行前用事前验尸与新会话去人称化隔离挑战，实施反迎合压力测试。
- [Constrained Toolbox Evaluator Loop](/concepts/constrained-toolbox-evaluator-loop) — 将创造型 Agent 拆为受限合法算子生成、可执行转换与客观 evaluator 闭环，控制错误扩散与过拟合。
- [Deterministic Analytics and LLM Reasoning Boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) — 区分概率性语义判断与确定性 SQL/数据分析，规范金标验证、统计纠偏、粒度聚合与缺失披露边界。
- [Dijkstra on AI Programming Formalization](/concepts/dijkstra-ai-programming-formalization) — 提炼 Dijkstra 思想对 AI 编程中规格化、窄接口、意图追溯与近似验证边界的启发。
- [Entropy and Entropy Increase](/concepts/entropy-and-entropy-increase) — 区分热力学熵、统计熵与信息熵，界定熵增成立的系统边界及软件工程反熵类比的使用限制。
- [AI Agent Layer Routing Decision Checklist](/concepts/hermes-layer-routing-decision-checklist) — 按五个正交职责维度与激活频率、执行增益、晋升净效用门禁拆分需求并路由至各层；MCP 可选。
- [AI Agent Model-Specific Harness Profiles](/concepts/hermes-model-specific-harness-profiles) — 区分模型适配、运行状态隔离和前缀缓存，按任务验证是否需要新配置。
- [Human-Machine Scientific Discovery and Verification Scarcity](/concepts/human-machine-scientific-discovery-verification-scarcity) — 以 Maxwell 问题和 EVA 等案例区分论文结论、机构自报、待审候选和范围有限的负面结果。
- [LLM Engineering Knowledge Map](/concepts/llm-engineering-knowledge-map) — LLM 工程能力分层导航地图，衔接安全、代码智能、评测与多智能体专题；教程描述不等于实验验证。
- [Local-First 同步中的确认镜像、Outbox 与冲突政策](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy) — 用确认镜像、持久化 Outbox、乐观视图与单调游标组织可恢复本地优先同步；仅在真实离线和恢复需求下采用。
- [MCP 无状态架构与授权安全边界](/concepts/mcp-stateless-architecture-and-authorization-boundaries) — MCP 2026-07-28 无状态逐请求架构、双时代探测、不可信工具注解原则及 OAuth 2.1 令牌隔离与授权安全边界。
- [Public Info Monitoring Automation Methodology](/concepts/public-info-monitoring-automation-methodology) — 只读公开信息监控方法论：结合 LKG 基线、CUSUM 变点检测、迟滞去重与低基率告警降噪，控制误报与故障域耦合。
- [Stateful Agent Environments and Grounded Verification](/concepts/stateful-agent-environments-and-grounded-verification) — 用环境、任务与验证器核对权威终态和副作用，区分单次成功与多次一致性。τ-bench 跨版本分数不可直接比较。
- [Typed AI Agent Boundaries](/concepts/typed-ai-agent-boundaries) — 通过强类型输入输出、语法约束解码、显式冲突返回、窄工具面、沙箱能力绑定与属性测试收敛 LLM 不确定性。

### 2. 上下文工程、记忆与技能演化 (Context Engineering, Memory & Skill Evolution)
- [Agent 闭环学习：从用户纠错到规则升级](/concepts/agent-closed-loop-learning-from-corrections-to-rules) — 从可审阅任务范围设计到用户纠错记录、泛化、影子验证与规则晋升；区分来源机制与项目自定门禁，来源人工修正口径待核实。
- [Agent Context Engineering](/concepts/agent-context-engineering) — Agent 上下文装配总原则：防御有效窗口退化、同键竞争稀释与多轮漂移，界定即时加载、记忆边界与出处债务；用决策变更测试压缩后的原文回查。
- [Agent Context — System Prompt, Tools and Examples](/concepts/agent-context-prompt-tools-and-examples) — 区分单条、整组和跨轮指令遵从率，检查工具候选是否完整及示例是否划清动作边界。
- [Agent Context — History, State and Bounded Processing](/concepts/agent-context-history-state-and-bounded-processing) — 上下文动态面裁剪：结合入窗前裁剪、观察掩码、轨迹折叠、强类型状态补丁、服务端压缩重挂载与子代理有界交接。
- [Agent Experience Consolidation Loops](/concepts/agent-experience-consolidation-loops) — 现行经验固化方法涵盖现场捕获、离线对账、分层路由与级联撤回。旧版本能力记录不能证明当前部署效果，研究增益不代表执行授权。
- [Agent Skill Governance and Reversible Skill State](/concepts/agent-skill-governance-and-reversible-state) — 将 Skill 作为受治理的程序性资产：控制模块粒度、禁止运行时自生成直接激活，并规范使用漏斗与可回滚状态分离。
- [Agent Knowledge Evolution and Meta-Skills](/concepts/agent-knowledge-evolution-and-meta-skills) — 区分外部知识复用与模型权重学习，说明持久知识演化规律及任务技能与支持设计元技能的边界。
- [Agentic GraphRAG：架构选型与适用边界](/concepts/agentic-graphrag-pattern-selection) — 按证据缺口在扁平混合检索、纵向下钻与有界多跳图遍历间选型，防范无证据拒答崩塌与枢纽爆炸。
- [AI Agent Document Fidelity Risk](/concepts/ai-agent-document-fidelity-risk) — 用 DELEGATE-52 区分多轮重构得分与单次编辑损失，识别静默改写并核查中间态。
- [Audience-Situation Content Briefs](/concepts/audience-situation-content-briefs) — 用受众真实情境、CEP 与 7W 框架重构内容简报，避免把搜索量直接等同于真实需求。
- [From Coping Skill Acquisition to Real-World Application](/concepts/coping-skill-application-and-imaginal-exposure) — 区分情绪调节技能的习得与现实应用，识别伪应对并用有界想象暴露检验练习是否真正减少回避。
- [文档解析的结构保真与中间表示](/concepts/document-parsing-structural-fidelity) — 核对表头、单位与脚注归属，按 DPP 0.1 的图示规则检查关系保真。表示规则不能证明解析器性能。
- [AI Agent Context Engineering Design Priorities](/concepts/hermes-context-engineering-design-priorities) — 上下文工程优先级：先预算控制、排序去重与缓存友好压缩，再历史衰减，并用关键事实保留探针检验压缩损失。
- [Wiki 知识新鲜度与断言证据绑定](/concepts/hermes-knowledge-freshness-and-claim-evidence) — 说明断言级来源绑定与证据导航，集中解释 OpenWiki 的检索对照和断言回放，区分引用支持度与稳定性。
- [AI Agent Memory Skills Wiki Boundaries](/concepts/hermes-memory-skills-wiki-boundaries) — 按记忆分类区分默认 memory、skills、wiki 与 sessions 的职责和晋升门槛，说明如何合并临时笔记并保留冲突项与并发更新。
- [AI Agent Skill Refactoring Methodology](/concepts/hermes-skill-refactoring-methodology) — Skill 重构与回归验证方法：结合信息隐藏、渐进式披露、程序/状态分离与双环演化收敛默认路径。
- [LLM Context Engineering Layer](/concepts/llm-context-engineering-layer) — 检索与 prompt 之间的上下文工程层：上下文化分块、两阶段重排、保真裁剪及 Agentic RAG 信任与漂移边界。
- [LLM Summary Identification Step](/concepts/llm-summary-identification-step) — 摘要前先识别文档证据边界与诚实留白，按类别核验原文事实、显式推断与建议，不把建议降级冒充事实。
- [Repository-Level Code Intelligence Layer](/concepts/repository-level-code-intelligence-layer) — 比较词法匹配、AST、LSP 和 SCIP 的定位能力，按样本、定位粒度和候选数解读命中率。

### 3. 工作流编排与代码工程 (Workflows, Orchestration & Coding)
- [Agent Autonomy Ladder for AI Agent Workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows) — 划分 Agent 控制流自主度轨道（确定性、编排、受限循环、有界多代理），结合 CSA v2.0 复合自主度控制、2026 HITL 中断陷阱与阶段非对称授权界定动态监督。
- [Agent Memory–Reflection–Planning Pipeline](/concepts/agent-memory-reflection-planning-pipeline) — 从事件检索到反思与计划，核对模拟时间、消融组共享经历和记忆实验的样本范围。
- [Agent Orchestration Production Tradeoffs](/concepts/agent-orchestration-production-tradeoffs) — 比较编排拓扑的成本、延迟、协调开销与控制力，说明四维选型与 MAF 1.0 演进边界。按依赖失效范围判断何时复用产物、局部重跑或重建。
- [Agent 工单：异步交接与任务状态](/concepts/agent-ticketing-for-async-handoffs) — 按发起者与执行者区分工单用途，为跨会话续接、异步审批和子任务交接保留最小状态与验收证据；模板为 Wiki 提炼。
- [Agentic Content Pipeline Design Patterns](/concepts/agentic-content-pipeline-design-patterns) — 用窄职责技能链、真实数据源、低成本中间产物与前置人工方向构建 Agent 内容生产流水线。
- [AI Coding Agent Workflow Types](/concepts/ai-coding-agent-workflow-types) — 分类 AI 编程代理四类交互模式（IDE、Terminal、PR、Cloud），结合绿地与成熟大仓实证差异选择协作方式。
- [AI Coding Assistant Context Budget Management](/concepts/ai-coding-assistant-context-budget-management) — 从 GitHub Copilot 的回读案例判断压缩能否节省完整任务成本，用符号图、选择性输出压缩与 Code Mode 隔离中间载荷。
- [AI Task Delegation Patterns from Local-Cloud Hybrid LLMs](/concepts/ai-task-delegation-patterns-from-local-cloud-hybrid-llms) — 抽象端云混合 LLM 的五种任务委派模式（任务包、计划落地、困难升级、草稿精修、交叉审查），结合 MinionS/xRouter/Planner-as-Router 经济学实证与脱敏校验边界。
- [Claude Code Practical Workflow Tips](/concepts/claude-code-practical-workflow-tips) — 区分会话循环、桌面与云端任务，说明版本期限、错过执行和多目录指令加载。
- [Codex Agent Workflow Layering](/concepts/codex-agent-workflow-layering) — 拆分仓库指令、配置优先级和技能发现，说明初始列表与显式调用的区别。
- [First-edit Economy for Coding Agents](/concepts/first-edit-economy-for-coding-agents) — 编码代理的首次编辑经济性：在有明确锚点与便宜验证时减少宽泛探索，小步编辑并立即验证。
- [Google SRE Gemini CLI Incident Response Pattern](/concepts/google-sre-gemini-cli-incident-response) — 受控 Agent 接入生产事故响应：结合错误预算燃烧率、遥测算子下推、闭集 Playbook 与枢轴审批实现先止血闭环。
- [AI Agent Workflow Layering and Adoption Order](/concepts/hermes-agent-workflow-layering-and-adoption-order) — 按判断需求选择规则、定时任务或目标循环；核算逐轮回传和程序编排的完整费用。
- [AI Agent Workflow Formalization Principles](/concepts/hermes-ai-workflow-formalization-principles) — 将自然语言意图收敛为可验证规格、窄接口、可执行技能与可回滚边界；代码审查收敛治理见子页。
- [AI Code Review Governance, Traceability, and Convergence](/concepts/ai-code-review-governance-and-convergence) — AI 生成代码的分层审查治理：双向追溯、增量变异测试、安全默认与 Slopsquatting 依赖准入、克隆膨胀监测及人类审查队列容量约束。
- [AI Agent Python Engineering Capability Checklist](/concepts/hermes-python-engineering-capability-checklist) — Python 工程检查清单：流式内存预算、异步取消清理与队列背压、Pydantic v2 严格解析及自由线程 GIL 门禁。
- [Loop Engineering for AI Agent Workflows](/concepts/loop-engineering-hermes-agent-workflow) — 用类型化信号、确定性调度器、Lyapunov 势函数、执行停止与有效终止之分、代理状态预算及静默失败接缝缩减组织有界计划—执行—验证—修正闭环，保留审批边界。
- [多智能体系统性失效模式](/concepts/multiagent-systemic-failure-modes) — 剖析多智能体同错共振、选择性复核反转、竞争式辩论坍塌与辩论翻转、少数派证据丢失、共谋与 `ASI08` 级联失效，严格区分群体共识与独立证据。
- [Subagent Orchestration Patterns](/concepts/subagent-orchestration-patterns) — 分类 inline、fan-out、pool、team 与跨边界 A2A 编排。用提前启动测试识别并行候选，核对读写冲突与 A2ABreak v3 委托隔离条件；区分单任务恢复与多任务统筹。
- [Chat to Agent Session Routing](/concepts/chat-to-agent-session-routing) — 区分回复地址、私有会话、执行身份与受众，说明多人线程隔离、显式发言与静默、回复目标绑定和接收去重。

### 4. 评测、验证与知识治理 (Evaluation, Verification & Governance)
- [ACA 源码：有效参数与评估预算](/concepts/fixed-budget-optimizer-selection-aca-case) — 仅依据固定 GitHub 提交解析 ACA 参数校验与移动算子，说明如何核对生效种群、评估预算与坐标尺度。
- [Agent Evaluation Rubric Calibration](/concepts/agent-evaluation-rubric-calibration) — 评分器选择、锁定 Rubric 与动态验证器设计，结合裁判偏差诊断与统计校准将分数限定为诊断指针。
- [Agent 失败闭环评估](/concepts/agent-failure-closed-loop-evaluation) — 从七种症状定位 Harness、Loop、Graph 的取证点，区分执行、规约与评测器问题。用占位符和截断写入示例说明如何自检评测器、设计成对差分回归。
- [Agent Research Evidence Gate](/concepts/agent-research-evidence-gate) — 从 Python 研究助手教程区分补证与复判，说明何时应停止作答。用五维证据检查防范校准失真与回声室。
- [Agent Self-Validation Loops](/concepts/agent-self-validation-loops) — 基于可观察环境反馈的自我验证闭环：结合确定性 Hook、进程外判分与防测试篡改护栏组织有界迭代。
- [Agent Skill Provider Governance Boundary](/concepts/agent-skill-provider-governance-boundary) — 多源 Skill 统一供给治理契约：命名空间遮蔽防御、最小权限及逐次参数授权，分离暴露门控与执行授权。
- [AI Agent Active-Surface Lifecycle Governance](/concepts/hermes-active-surface-lifecycle-governance) — 活跃治理面的基线、校准、晋升、重基线与退役生命周期，控制上下文房租并防止规则只增不减；不把体积比或效用示意式作为自动退役授权。
- [AI Agent Context Layer Operating Rules](/concepts/hermes-context-layer-operating-rules) — 上下文层装配操作规则：以单屏七步清单、五项反熵运行时门禁与事实保留探针治理会话工作集与子代理交接。
- [Human and AI Agent Shared Knowledge Architecture](/concepts/hermes-knowledge-architecture) — 人类与 AI 双一等公民共享知识架构、双入口导航、离线编译摊销损益边界及冲突感知知识对象设计。
- [Shared Wiki Operating Flow](/concepts/hermes-knowledge-base-operating-flow) — 共享知识库端到端操作流：公开准入、提案与提交门禁分离、离线对账、检索门禁与授权回写。
- [AI Agent Memory Governance Notes](/concepts/hermes-memory-governance-notes) — Memory 减脂与跨层路由规则：结合衰减与存储/检索解耦界定归属边界，并用双时态区分事实演进与勘误。
- [AI Agent Retrieval Priority and Answer Path](/concepts/hermes-retrieval-priority-and-answer-path) — 按问题选择检索路径，用 Freshness Gate 核对增改断言、局部期限、替代与冲突，沿来源回查原始依据。
- [Wiki Lint and Health Check Standards](/concepts/hermes-wiki-lint-and-health-check-standards) — 区分结构门禁与只读提醒，检查元数据、来源指纹和别名，提前安排集中到期的内容复核。
- [Wiki Page Writing Standards](/concepts/hermes-wiki-page-writing-standards) — 说明长页 Summary 与章节路由、Relations 和就近引源，分清页面来源与局部核验范围。
- [Production Agent Evaluation Baselines](/concepts/production-agent-evaluation-baselines) — 定义延迟、缓存和每个正确答案的成本，区分单侧非劣效检验与双单侧等效检验。
- [Production AI Agent Evaluation Framework](/concepts/production-ai-agent-evaluation-framework) — 从检索、生成、行为和运营定位失败，分开核对任务结果、必要输出和过程合规。
- [Agent 部署前结构回归与工具轨迹调试](/concepts/agent-pre-deploy-regression-and-trace-debugging) — 工具调用六步调试证据链、OTel（含 Weaver 实时校验与评估事件）/MCP 带外零敏感载荷追踪、零出站与切点回放及静默截断混沌回归探针。
- [Progressive Knowledge System Growth](/concepts/progressive-knowledge-system-growth) — 知识系统渐进式生长原则：先由真实问题产生内容，再让结构、链接与自动化从反复摩擦中演进，防范维护税。
- [少样本 AI 评测中的重复任务、伪重复与统计功效](/concepts/repeated-measures-statistical-power-for-ai-evaluation) — 区分主体数、重复任务数与独立样本量，按相关结构判断设计效应和聚类标准误是否适用。
- [System Governance Operating Model](/concepts/system-governance-operating-model) — 系统治理运行模型：结合必要多样性、良调节器与杠杆点层级及本地受控治理“实现≠有效”实证，管理 LifeOS 与 AI Agent 的分层边界、扩张节奏与结构健康。
- [Wiki Ingestion Workflow](/concepts/wiki-ingestion-workflow) — 外部材料标准入库流程：公开准入与再发布核查、来源等价与依赖反查、五类最小补丁分类、四项反失真边界与验证闭环。

### 5. 个人操作系统与投资决策 (LifeOS, Systems & Investment)
- [CompanyOS to LifeOS Filesystem Philosophy](/concepts/companyos-to-lifeos-filesystem-philosophy) — 提炼从 CompanyOS 到 LifeOS 的文件系统即状态、命名空间隔离与最小权威治理思想及适用边界。
- [Family Education Operating Model](/concepts/family-education-operating-model) — 家庭教育运行模型：以孩子适配、基本心理需要与父母自主支持元分析、发展性工作记忆边界、AI 学习护栏实证及家庭可持续为核心决策变量。
- [AI Agent LifeOS Executable Architecture](/concepts/hermes-lifeos-executable-architecture) — LifeOS 可执行参考架构：结合快慢时间尺度解耦、Context Rot、本地治理控制面与 Agent OS 分层实证，按阶段组织 `wiki / memory / skills / cron / MCP / profiles`。
- [AI Agent LifeOS Layer Boundary Contract](/concepts/hermes-lifeos-layer-boundary-contract) — LifeOS 七层架构的保护域、职责准入、越界禁令与升降级契约，严格分离领域知识与运行时权限隔离。
- [Trend-Following Trading System (Summary of Leontraveller Public Notes)](/concepts/leontraveller-trading-and-investment-system) — 整理 Leontraveller 公开笔记中的顺势交易、仓位、止损、控回撤与复盘纪律，并说明动量与止损理论边界。
- [LifeOS Overview](/concepts/lifeos-overview) — LifeOS 可配置总览模板：定义可选领域、跨域参数耦合矩阵、睡眠/脱离/财务认知带宽约束与公开/私有边界，不保存个人状态。
- [Money as Tool and Investment-vs-Consumption Framework](/concepts/money-as-tool-and-investment-vs-consumption-framework) — 结合财务稀缺认知带宽边界、花钱买时间实验与心理账户理论，区分金钱作为自由工具、投资资产与消费支出，以现金缓冲保留选择权并评估自我投资失败承受力。
- [Ordinary Investor Investment System](/concepts/ordinary-investor-investment-system) — 普通人长期投资体系：恒定混合再平衡、股债相关性切换、行为差距/主动跑输/个股偏态量化基线、个股基本面八卡路由与行为纪律。
- [Portfolio Construction and Multi-Asset Diversification](/concepts/portfolio-construction-and-multi-asset-diversification) — 多资产组合构建边界：国际分散与股债汇率对冲不对称性、通胀制度替代分散工具（TIPS/黄金/商品/趋势）常态取舍及因子出版后衰减与跟踪误差陷阱。
- [Household Fund Layering Model](/concepts/household-fund-layering-model) — 家庭资金参数化三桶分层模型：分离安全层、配置层与教育目标层，兼顾序列回报风险与人力资本耦合。
- [Personal Growth Operating Model](/concepts/personal-growth-operating-model) — 个人成长运行模型：结合刻意练习边界、认知负荷、注意力残留、睡眠限制失准与下班心理脱离实证及双环复盘，强调无辅助迁移验证。
- [Investment Risk Control Framework](/concepts/investment-risk-control-framework) — 双层投资风控框架与参数契约：核心仓再平衡、进攻仓 1R/敞口/同驱动簇/回撤熔断（$G = DD/(1-DD)$）、杠杆损耗、分数凯利估计误差、跳空现金锁与涨跌停微观结构边界（1952 原论文全文待补核）。
- [Work and Career Operating Model](/concepts/work-and-career-operating-model) — 工作与职业运行模型：人力资本分层与 2024–2026 AI 时代编码/默会知识重定价实证、下班心理脱离恢复边界、探索—利用平衡及家庭约束协调。
- [A 股双轨投研协作总纲：a-share-research 与 a-share-durable](/concepts/dual-track-investment-research-charter) — 系统研究与自主探索各自选题、取证和定价。区分自然重合、中性同题与定向反证，明确正式资金决定的归属及独立性验收。
- [周期利润正常化与低市盈率陷阱](/concepts/company-analysis/cyclical-earnings-normalization) — 公司分析方法卡：比较跨周期利润、产能时滞、期货/现货口径与成本曲线，识别景气顶点低 PE 与高股息陷阱。
- [增长、再投资与资本回报](/concepts/company-analysis/growth-reinvestment-and-return-on-capital) — 公司分析方法卡：核对再投资率与 ROIC 口径（含研发/组织资本与租赁跨准则调整），检验增长是否创造超额价值。
- [价格隐含预期分析（反向估值）](/concepts/company-analysis/price-implied-expectations-analysis) — 公司分析方法卡：从当前市值反推隐含经营门槛，结合历史基准率与残差收益锚定判断预期修正空间。
- [自由现金流与估值口径](/concepts/company-analysis/free-cash-flow-and-valuation-basis) — 区分 FCF、FCFF、FCFE 与所有者盈余。按实际采用的准则核对比较数，云厂商 FCF 预测只作当时预期。
- [盈利质量与现金转化](/concepts/company-analysis/earnings-quality-and-cash-conversion) — 从应计、反向保理和费用明细分析利润与经营现金流差异。DISE 与 IFRS 18 分别查证，按报告期和实际披露判断。
- [资产负债表、偿债能力与财务困境风险](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk) — 公司分析方法卡：结合到期墙、反向保理隐性负债、Z-score、动态风险率/朴素违约距离与困境风险之谜，防范永久本金损失。
- [公司治理、股权结构与中小股东代理风险](/concepts/company-analysis/corporate-governance-and-agency-risk) — 公司分析方法卡：核查两权分离掏空、跨市场股权质押分化、高管薪酬短期主义及审计师辞任/公司层面内控重大缺陷红旗。
- [竞争优势持续期与资本配置](/concepts/company-analysis/competitive-advantage-period-and-capital-allocation) — 公司分析方法卡：结合分行业 ROIC 衰减率与转移矩阵、回购 EPS 增厚陷阱及并购 SVAR 风险公式，评估护城河持续期与资本配置质量。

### 6. 软件工程基础法则 (Software Engineering Laws)
- [Software Engineering Laws — Architecture](/concepts/software-engineering-laws/software-engineering-laws-architecture) — 架构法则地图：CAP/PACELC 分布式权衡、Hyrum 定律隐式接口、抽象泄漏、复杂性演化与跨平台选型成本。
- [Software Engineering Laws — Decisions](/concepts/software-engineering-laws/software-engineering-laws-decisions) — 决策法则地图：确认偏差与证伪思维、达克效应边界、Lindy 效应、沉没成本与奥卡姆剃刀。
- [Software Engineering Laws — Design](/concepts/software-engineering-laws/software-engineering-laws-design) — 设计法则地图：DRY 与 AHA 抽象取舍、KISS、迪米特法则调用耦合、里氏替换原则与 YAGNI。
- [Software Engineering Laws — Planning](/concepts/software-engineering-laws/software-engineering-laws-planning) — 规划法则地图：Gilb/Goodhart 代理指标失真、工期估算偏差、收尾成本与过早优化时机。
- [Software Engineering Laws — Quality](/concepts/software-engineering-laws/software-engineering-laws-quality) — 质量法则地图：破窗效应、童子军军规、测试金字塔、Postel 定律与 RFC 9413 边界及技术债演化。
- [Software Engineering Laws — Scale](/concepts/software-engineering-laws/software-engineering-laws-scale) — 规模法则地图：串行瓶颈、Amdahl 固定负载加速、Gustafson 规模化加速公式与网络效应。
- [Software Engineering Laws — Teams](/concepts/software-engineering-laws/software-engineering-laws-teams) — 区分潜在沟通通道与实际协调成本、群体规模估计与硬上限，结合康威定律、巴士因子和组织晋升机制分析团队风险。

## Operations
- [Agent Shared Wiki Index](/operations/agent-shared-wiki-index) — 先筛选 catalog 再分段读原页。用两个只读示例区分来源反查与旧页承接，写入须另有授权。

## Comparisons
- [a-share-research 与 a-share-durable：架构、提示词与估值对照](/comparisons/a-share-research-vs-a-share-durable) — 沿研究队列与研究会话追踪证据、记忆、估值和资金约束。区分可公开复核的版本、有限设计观察与待验证的改进。
- [智能体中心与能力中心：跨端接手研究，还是只共享结果？](/comparisons/agent-centric-vs-capability-centric-architecture) — 对比由客户端自行分析和由应用托管研究，说明 Web/MCP 如何共用独立计算规则；以 Pi Durable 1.10.0 为例区分工具可见性、授权与重放。
- [Anthropic Knowledge-Wiki 批处理蒸馏与受治理持久 Wiki 架构对照](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki) — 对照有界语料批处理蒸馏与受治理持久 Markdown Wiki 的并发一致性、门禁、缺口消解及阅读经济学。
- [Agent 记忆写入范式与长期评测基准对照](/comparisons/agent-memory-architectures-and-evaluation-benchmarks) — 横向比较五类 Agent 记忆写入范式及其状态隔离边界，汇总 LongMemEval、MemoryArena 等基准审计陷阱。
- [Agent 工具与跨边界互操作范式对照](/comparisons/agent-tool-and-interoperability-paradigms) — 比较工具暴露与授权边界，区分输入量、缓存账单、工具池规模和实际噪声。
- [Dijkstra EWD667 vs 2026 AI Programming Article](/comparisons/dijkstra-ewd667-vs-ai-programming-article) — 对照 EWD667 原文与 2026 AI 编程观点在自然语言模糊性、形式化契约、出处债务与认知风险上的异同。
- [Agent 事故响应接入：职责与安全边界](/comparisons/hermes-vs-google-sre-agentic-incident-response) — 结合有状态 SRE 基准与 MCP 真实漏洞，以遥测下推、日志污点隔离、不退化回退与流量浸泡评估接入安全边界。
- [Leontraveller vs Ordinary Investor Investment System](/comparisons/leontraveller-vs-ordinary-investor-investment-system) — 结合行为投资组合理论（BPT-MA），对照长期核心配置底盘与主动趋势进攻交易的心理账户分工与冲突边界。

## Queries
- [Agent Architecture Primary-Paper Map](/queries/agent-architecture-primary-paper-map) — 按设计问题索引第一代 Agent 奠基论文（ReAct 等）与 2024–2026 第二代生产原语的机制和定量边界。
- [Software Engineering Laws Decision Map](/queries/software-engineering-laws-decision-map) — 按工程问题检索 56 条法则、形式化边界与跨类别取舍，附英文摘录来源与再使用说明。
- [OKF Concepts for AI Agent Wiki Governance Assessment](/queries/okf-for-hermes-wiki-governance-assessment) — 对照 OKF v0.3 原文，解释直接读库时的收录范围、保留文件、来源和生命周期差异。Google Cloud Catalog 案例基于 v0.2。
- [Wiki 跨源证据导航离线评测方案与拓扑基线](/queries/wiki-cross-source-evidence-navigation-benchmark) — 对照正式页候选、实际入包片段及原始来源，收录 Q1–Q8、H1–H4、五道新题与 Q5/Q8 历史包，保留 Top-6 渐进读取规程（端到端问答仍为 NOT_RUN）。
- [AI Agent Layer Routing Edge Cases](/queries/hermes-layer-routing-edge-cases) — 沉淀 AI Agent 层间路由中 10 类易混淆边界案例，按正交职责维度与晋升净效用门禁给出裁决规则。
- [AI Agent Layer Routing Sample Cases](/queries/hermes-layer-routing-sample-cases) — AI Agent 层间路由典型样例：按职责与授权校准 wiki、memory、skill、cron 和 MCP 归类。
- [Using AI Agent for AI Coding with Typed Boundaries](/queries/how-i-should-use-hermes-for-ai-coding-with-typed-boundaries) — 反熵 AI 编程主查询入口：整合复杂度分流、类型边界、首次编辑经济性、沙箱编排与有界清理；示例不表示已部署。
- [Combining Two Investment Frameworks](/queries/combining-two-investment-frameworks) — 基于 BPT-MA 心理账户防火墙组合长期配置与主动交易双框架：长期制度管底盘，主动风控管进攻，严禁混仓。
- [公司基本面分析决策地图](/queries/company-analysis-decision-map) — 按四步尽调路由八张方法卡，核对报告期、采用的准则与筛查假设，再衔接组合与风控门禁。
- [主动交易执行与复盘决策地图](/queries/tactical-trading-execution-decision-map) — 主动交易生命周期总入口：按开仓前、仓位核算、持仓管理与盘后复盘四阶段路由 11 篇战术查询页。
- [Investment Pre-Trade Risk Checklist](/queries/pre-trade-risk-checklist) — 通用下单前风险清单：核对资金层、退出计划与 1R、名义敞口、同驱动簇、在途总风险及回撤红线。
- [When Not to Trade](/queries/when-not-to-trade) — 默认停手与禁止交易情境：防范过度交易损耗，拦截进攻仓摊平亏损、情绪补仓、越权单与无退出计划交易。
- [Reviewing a Losing Position](/queries/losing-position-review-method) — 亏损仓复盘方法：识别处置效应与回本效应，区分正常波动与结构失效，避免把止损单拖成长线死扛。
- [Scaling Into and Out of a Position](/queries/position-scaling-method) — 分批进出仓方法：核心仓按配置再平衡；进攻仓防赌场钱效应，仅顺势非递增分层并合并核算总风险上限。
- [Position Sizing by Risk Budget](/queries/position-sizing-method) — 以隔离进攻仓当前净值计算单笔风险预算，按单位风险和最小交易批量定仓，并检查组合敞口与跳空风险。
- [Managing a Winning Position](/queries/winning-position-risk-management) — 盈利仓风险管理：防范过早止盈与赌场钱效应，用结构移动止损与固定 1R 分母平衡利润保护与趋势延续。
- [Deciding Between Inaction and Action](/queries/inaction-vs-action-decision-framework) — 不行动与行动裁决框架：识别行动偏误与换手摩擦损耗，区分条件化等待与止损/再平衡刚性执行。
- [Building a Post-Trade Review Loop](/queries/post-trade-review-loop) — 交易后复盘闭环：结合过程合规性与 R 倍数分布区分执行偏差与模型缺口，用单步修正提升执行力。
- [Detecting Repeat Trading Mistakes](/queries/repeat-mistake-detection-in-trading) — 重复错误识别：区分过程违背与合规亏损，按频次与累计 R 拖累过滤小样本假阳性过拟合。
- [Converting Trading Lessons into Hard Rules](/queries/trading-lessons-to-hard-rules) — 交易教训升级硬规则判据：用 `IF-THEN` 执行意图将高频高代价教训编译为可验证参数约束，并定期修剪。
- [Keeping a Trading System Small and Executable](/queries/minimal-executable-trading-system) — 交易系统做减法：用快省启发式与防多重检验过拟合控制规则数量，保留少数高阻断力可执行规则。
- [Wiki 知识新鲜度改造：通用原则与历史决策（已关闭记录）](/queries/hermes-wiki-knowledge-freshness-improvement-plan) — 仅供追溯 2026-08-26 的决策。现行方法见[断言证据绑定](/concepts/hermes-knowledge-freshness-and-claim-evidence#当前规则与历史边界)，复用前查 [Freshness Gate](/concepts/hermes-retrieval-priority-and-answer-path#freshness-gatecanonical-agent-契约)。
- [Agent 经验固化能力评估：通用框架与历史案例（已关闭记录）](/queries/hermes-agent-experience-consolidation-capability-assessment) — 保留通用核查框架，产品线索仅限 Hermes v0.13.0 当时的文档与议题。现行方法见[经验固化闭环](/concepts/agent-experience-consolidation-loops)。

